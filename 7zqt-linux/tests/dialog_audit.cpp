// Inspect and capture actual shipped dialogs and their complete choice lists.
#include "QtLang.h"
#include "QtCompressDialog.h"
#include "QtCompressOptionsDialog.h"
#include "QtExtractDialog.h"
#include "QtExtractPrompts.h"
#include "QtMemDialog.h"
#include "QtProgressDialog.h"
#include "QtHashMethodsDialog.h"
#include "QtHashResultsDialog.h"
#include "fm/QtFileManagerWindow.h"
#include "fm/QtPanel.h"
#include "fm/QtFolderModel.h"
#include "fm/QtOptionsDialog.h"
#include "fm/QtPropertiesDialog.h"
#include "fm/QtSplitDialog.h"
#include "fm/QtLinkDialog.h"
#include "fm/QtBenchmarkDialog.h"
#include <QtWidgets>
#include <QJsonDocument>
#include <QJsonArray>
#include <QJsonObject>
#include <QTemporaryDir>
#include <functional>

namespace {
void settle() { QEventLoop loop; QTimer::singleShot(100, &loop, &QEventLoop::quit); loop.exec(); }
struct Audit {
  QString out;
  QJsonArray entries;
  bool ok = true;
  void record(QWidget &w, const QString &name) {
    settle();
    QStringList texts, identifiers, hardware;
    auto add = [&](const QString &s) { if (!s.trimmed().isEmpty()) texts << s; };
    add(w.windowTitle());
    for (auto *child : w.findChildren<QWidget*>()) {
      if (!child->isVisibleTo(&w)) continue;
      add(child->toolTip()); add(child->accessibleName());
      if (auto *v = qobject_cast<QLabel*>(child)) {
        add(v->text());
        if(v->objectName()==QStringLiteral("benchmarkSystemInfo")) hardware << v->text();
        if(v->text().contains(QLatin1Char('&')) && !v->text().contains(QLatin1Char('<')) && !v->buddy()) {
          fprintf(stderr,"UNBOUND mnemonic %s: %s\n",name.toUtf8().constData(),v->text().toUtf8().constData()); ok=false;
        }
      }
      if (auto *v = qobject_cast<QAbstractButton*>(child)) add(v->text());
      if (auto *v = qobject_cast<QGroupBox*>(child)) add(v->title());
      if (auto *v = qobject_cast<QLineEdit*>(child)) add(v->placeholderText());
      if (auto *v = qobject_cast<QComboBox*>(child)) for (int i=0;i<v->count();++i) {
        add(v->itemText(i));
        if(v->objectName()==QStringLiteral("languageChoice") && !v->itemData(i).toString().isEmpty() && v->itemData(i).toString()!=QStringLiteral("-")) identifiers << v->itemText(i);
      }
      if (auto *v = qobject_cast<QTabWidget*>(child)) for (int i=0;i<v->count();++i) add(v->tabText(i));
      if (auto *v=qobject_cast<QTreeView*>(child)) {
        if(v->model() && v->header()->isVisibleTo(&w))
          for(int i=0;i<v->model()->columnCount();++i) add(v->model()->headerData(i,Qt::Horizontal).toString());
      }
      if (auto *v = qobject_cast<QTableWidget*>(child)) {
        for (int i=0;i<v->columnCount();++i) if (v->horizontalHeaderItem(i)) add(v->horizontalHeaderItem(i)->text());
        for (int i=0;i<v->rowCount();++i) if (v->item(i,0)) add(v->item(i,0)->text());
      }
    }
    for(auto *action : w.findChildren<QAction*>()) { add(action->text()); add(action->toolTip()); }
    texts.removeDuplicates(); texts.sort();
    QJsonArray list; for (const QString &s : texts) list.append(s);
    entries.append(QJsonObject{{"dialog",name},{"title",w.windowTitle()},{"texts",list},{"language_identifiers",QJsonArray::fromStringList(identifiers)},{"hardware_identifiers",QJsonArray::fromStringList(hardware)}});
    if (!w.grab().save(out + QLatin1Char('/') + name + QStringLiteral(".png"))) ok=false;
  }
  void show(QDialog &d, const QString &name) { d.show(); record(d,name); d.hide(); }
  void modal(const QString &name, const std::function<void()> &open) {
    bool captured=false;
    QTimer timer; timer.setSingleShot(true);
    QObject::connect(&timer, &QTimer::timeout, [&] {
      auto *modal=qobject_cast<QDialog*>(QApplication::activeModalWidget());
      if (modal) { record(*modal,name); captured=true; modal->reject(); }
    });
    timer.start(120);
    open();
    timer.stop();
    if (!captured) { fprintf(stderr,"MISSING dialog %s\n",name.toUtf8().constData()); ok=false; }
  }
};
}

int QtRunDialogAudit(const QString &out)
{
  QDir().mkpath(out);
  Audit audit{out};
  CREATE_CODECS_OBJECT
  if (codecs->Load()!=S_OK) return 1;
  QtCompressDialog compress; compress.ArcFormats=&codecs->Formats;
  compress.Info.ArcPath=L"sample.7z"; compress.fillFromState();
  for (const char *format : {"7z","zip","tar"}) {
    compress.selectFormatByName(UString(format));
    audit.show(compress,QStringLiteral("compress-")+QString::fromLatin1(format));
  }
  compress.selectFormatByName(UString("7z"));
  QtCompressOptionsDialog compressionOptions; compressionOptions.ArcFormats=&codecs->Formats;
  compressionOptions.loadFromInfo(compress.Info); audit.show(compressionOptions,"compression-options");
  QtExtractDialog extract; extract.ArcPath=L"sample.7z"; extract.DirPath=L"/tmp/output/";
  extract.fillFromState(); audit.show(extract,"extract");
  QtProgressDialog progress; audit.show(progress,"progress");
  QtHashMethodsDialog methods; audit.show(methods,"hash-methods");
  CHashBundle bundle;
  bundle.NumFiles=2; bundle.NumDirs=1; bundle.FilesSize=4096;
  bundle.SetMethods(UStringVector());
  CPropNameValPairs pairs; Qt_AddHashBundleRes(pairs,bundle);
  QtHashResultsDialog hashes(pairs); audit.show(hashes,"hash-results");
  QtPasswordPrompt password; QString pw; bool accepted=false;
  audit.modal("password",[&]{ password.Ask(&pw,&accepted); });
  QtOverwritePrompt overwrite; int answer=0;
  audit.modal("overwrite",[&]{ overwrite.Ask("existing.txt","4096","2026-11-15","new.txt","8192","2026-11-15",&answer); });
  QtMemDialog memory; int limit=1; bool save=false,remember=false,skip=false;
  audit.modal("memory",[&]{ memory.Ask(8,1,false,"sample.7z","file.txt",true,&limit,&save,&remember,&skip,&accepted); });
  QtSplitDialog split; split.FilePath=L"sample.bin"; split.Path=L"/tmp/output/";
  split.fillFromState(); audit.show(split,"split");
  QtLinkDialog link; link.From=L"/tmp/new-link"; link.To=L"/tmp/source";
  link.fillFromState(); audit.show(link,"link");
  QtBenchmarkDialog bench;
  bench.Sync.NumThreads=1;bench.Sync.DictSize=(UInt64)1<<20;bench.Sync.Level=1;bench.Sync.NumPasses_Limit=1;
  bench.initFromState();audit.show(bench,"benchmark");bench.Sync.SendExit();bench.close();
  QtOptionsDialog options; options.Settings.Load(); options.fillFromState(); options.show();
  auto *tabs=options.findChild<QTabWidget*>();
  if (!tabs) return 1;
  for (int i=0;i<tabs->count();++i) { tabs->setCurrentIndex(i); audit.record(options,QStringLiteral("fm-options-%1").arg(i)); }
  options.hide();
  QTemporaryDir fixture;
  QFile input(fixture.path()+"/sample.txt"); input.open(QIODevice::WriteOnly);input.write("fixture\n");input.close();
  UString path(fixture.path().toStdWString().c_str());
  QtFileManagerWindow fm(path,path,false); fm.show(); settle();
  auto selectFile=[&] {
    auto *model=fm.leftPanel()->model();
    for(int i=0;i<model->rowCount();++i) if(model->itemName(i)==L"sample.txt") { fm.selectRowForTest(fm.leftPanel(),i); break; }
    fm.focusPanelForTest(fm.leftPanel());
  };
  selectFile();
  audit.record(fm,"fm-main");
  audit.modal("fm-properties",[&]{ fm.doProperties(); });
  audit.modal("fm-copy",[&]{ fm.doCopyMove(false); });
  audit.modal("fm-move",[&]{ fm.doCopyMove(true); });
  audit.modal("fm-rename",[&]{ fm.doRename(); });
  audit.modal("fm-create-folder",[&]{ fm.doCreateFolder(); });
  audit.modal("fm-create-file",[&]{ fm.doCreateFile(); });
  audit.modal("fm-select",[&]{ fm.doSelectByMask(true); });
  audit.modal("fm-deselect",[&]{ fm.doSelectByMask(false); });
  audit.modal("fm-delete",[&]{ fm.doDelete(true); });
  audit.modal("fm-comment",[&]{ fm.doComment(); });
  audit.modal("fm-about",[&]{ QMetaObject::invokeMethod(&fm,"onAbout",Qt::DirectConnection); });
  audit.modal("fm-history",[&]{ QMetaObject::invokeMethod(&fm,"onFoldersHistory",Qt::DirectConnection); });
  QtPropertiesDialog properties; properties.Folder=fm.leftPanel()->model()->currentFolder(); properties.Index=0;
  properties.fill(); properties.show();
  audit.modal("fm-property-value",[&]{ QMetaObject::invokeMethod(&properties,"showValueForRow",Qt::DirectConnection,Q_ARG(int,0)); });
  properties.hide();
  compress.show();
  audit.modal("browse-archive",[&]{ QMetaObject::invokeMethod(&compress,"onBrowse",Qt::DirectConnection); });
  compress.hide(); extract.show();
  audit.modal("browse-extract",[&]{ QMetaObject::invokeMethod(&extract,"onBrowse",Qt::DirectConnection); });
  extract.hide(); options.show();
  audit.modal("browse-editor",[&]{ QMetaObject::invokeMethod(&options,"onBrowseEditor",Qt::DirectConnection); });
  options.hide();
  fm.hide();
  QFile manifest(out+"/manifest.json");
  if (!manifest.open(QIODevice::WriteOnly)) return 1;
  manifest.write(QJsonDocument(audit.entries).toJson());
  printf("UI_AUDIT: %lld actual dialog views, language=%s [%s]\n",(long long)audit.entries.size(),QtLang_Get(1).IsEmpty()?"English":QString::fromWCharArray(QtLang_Get(1).Ptr()).toUtf8().constData(),audit.ok?"PASS":"FAIL");
  return audit.ok?0:1;
}
