// Compiles the actual archiver dialogs and engine; no replacement UI.
#include "../../../Common/MyInitGuid.h"
#include "../../ICoder.h"
#include "../../IPassword.h"
#include "../../IProgress.h"
#include "../../Archive/IArchive.h"
#include "../Common/IFileExtractCallback.h"
#include "../FileManager/IFolder.h"
#include "QtCompressDialog.h"
#include "QtExtractDialog.h"
#include "QtExtractCallback.h"
#include "QtMemDialog.h"
#include "QtProgressDialog.h"
#include <atomic>
#include <thread>
#include <cstdlib>
#include "QtLang.h"
#include "QtHostServices.h"
#include <QtWidgets/QApplication>
#include <QtWidgets/QComboBox>
#include <QtWidgets/QCheckBox>
#include <QtWidgets/QLineEdit>
#include <QtWidgets/QPushButton>
#include <QtWidgets/QDialogButtonBox>
#include <QtWidgets/QScrollArea>
#include <QtWidgets/QLabel>
#include <QtWidgets/QListWidget>
#include <QtWidgets/QProgressBar>
#include <QtCore/QDir>
#include <QtCore/QTemporaryDir>
#include <QtCore/QFile>
#include <QtCore/QTimer>
#include <QtGui/QPalette>
#include <QtGui/QScreen>
#include <QtTest/QTest>
#include <cstdio>
bool g_DisableUserQuestions = false;
#define REQUIRE(condition) do { if (!(condition)) { fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #condition); return 1; } } while (0)
int main(int argc, char **argv)
{
  QApplication app(argc, argv);
  if (qEnvironmentVariableIsSet("CAPTURE_DESKTOP")) {
    return app.primaryScreen()->grabWindow(0).save(qEnvironmentVariable("CAPTURE_DESKTOP")) ? 0 : 1;
  }
  QtLang_InstallQtTranslator();
  app.setApplicationName("7zqt-dialog-regression");
  app.setOrganizationName("7zqt-tests");
  if (qEnvironmentVariableIsSet("TEST_AUTO_LANGUAGE"))
    QtLang_LoadConfigured();
  if (qEnvironmentVariableIsSet("TEST_EXPECT_GERMAN"))
    REQUIRE((QtUiText(QStringLiteral("Use archive subfolder")) != QStringLiteral("Use archive subfolder")) == (qEnvironmentVariable("TEST_EXPECT_GERMAN") == "1"));
  if (qEnvironmentVariable("TEST_LANGUAGE") == "de")
    REQUIRE(QtLang_LoadFile(FString(qEnvironmentVariable("TEST_LANG_FILE").toUtf8().constData())));
  if (qEnvironmentVariableIsSet("TEST_DARK")) {
    app.setStyle("Fusion");
    QPalette p;
    p.setColor(QPalette::Window, QColor(40,40,40));
    p.setColor(QPalette::WindowText, Qt::white);
    p.setColor(QPalette::Base, QColor(25,25,25));
    p.setColor(QPalette::Text, Qt::white);
    p.setColor(QPalette::Button, QColor(55,55,55));
    p.setColor(QPalette::ButtonText, Qt::white);
    p.setColor(QPalette::Highlight, QColor(40,110,180));
    p.setColor(QPalette::Disabled, QPalette::WindowText, QColor(145,145,145));
    p.setColor(QPalette::Disabled, QPalette::Text, QColor(145,145,145));
    p.setColor(QPalette::Disabled, QPalette::ButtonText, QColor(145,145,145));
    app.setPalette(p);
  }
  if (qEnvironmentVariable("TEST_LANGUAGE") == "de") {
    REQUIRE(QtUiText(QStringLiteral("Use archive subfolder")) == QString::fromUtf8("Archiv-Unterordner verwenden"));
    REQUIRE(QCoreApplication::translate("QPlatformTheme", "Cancel") == QString::fromUtf8("Abbrechen"));
  }
  {
    const QByteArray savedPath=qgetenv("SEVENZIP_HOST_PATH"), savedLib=qgetenv("SEVENZIP_HOST_LD_LIBRARY_PATH");
    qputenv("SEVENZIP_HOST_PATH","/usr/bin:/bin"); qputenv("SEVENZIP_HOST_LD_LIBRARY_PATH","");
    const auto host=QtHostEnvironment();
    REQUIRE(host.value(QStringLiteral("PATH"))==QStringLiteral("/usr/bin:/bin"));
    REQUIRE(!host.contains(QStringLiteral("LD_LIBRARY_PATH")) && !host.contains(QStringLiteral("PYTHONHOME")));
    REQUIRE(!host.contains(QStringLiteral("QT_PLUGIN_PATH")) && !host.contains(QStringLiteral("APPIMAGE")));
    QTemporaryDir hostTools;
    QFile tool(hostTools.path()+QStringLiteral("/sevenzip-host-probe"));
    REQUIRE(tool.open(QIODevice::WriteOnly));
    tool.write("#!/bin/sh\n[ -z \"${LD_LIBRARY_PATH-}\" ] || exit 3\nprintf '%s' \"$1\" > \"$2\"\n");
    tool.close(); REQUIRE(tool.setPermissions(QFile::ReadOwner|QFile::WriteOwner|QFile::ExeOwner));
    const QByteArray originalPath=qgetenv("PATH");
    qputenv("PATH","/missing-parent-path");qputenv("SEVENZIP_HOST_PATH",hostTools.path().toUtf8());
    const QString literal=QStringLiteral("literal ' $() % with spaces"), output=hostTools.path()+QStringLiteral("/args");
    REQUIRE(QtStartHostDetached(QStringLiteral("sevenzip-host-probe"),{literal,output}));
    for(int i=0;i<100 && !QFile::exists(output);++i) QTest::qWait(10);
    QFile received(output); REQUIRE(received.open(QIODevice::ReadOnly)); REQUIRE(QString::fromUtf8(received.readAll())==literal);
    if(originalPath.isNull()) qunsetenv("PATH");else qputenv("PATH",originalPath);
    if(savedPath.isNull()) qunsetenv("SEVENZIP_HOST_PATH"); else qputenv("SEVENZIP_HOST_PATH",savedPath);
    if(savedLib.isNull()) qunsetenv("SEVENZIP_HOST_LD_LIBRARY_PATH"); else qputenv("SEVENZIP_HOST_LD_LIBRARY_PATH",savedLib);
    printf("PASS clean host-process environment for external apps\n");
  }
  CREATE_CODECS_OBJECT
  REQUIRE(codecs->Load() == S_OK);
  QtCompressDialog dialog;
  dialog.ArcFormats = &codecs->Formats;
  dialog.Info.ArcPath = UString(L"Beispiel ä 日本語.7z");
  dialog.fillFromState();
  REQUIRE(dialog.selectFormatByName(UString("7z")));
  REQUIRE(dialog.selectLevelByValue(5));
  REQUIRE(dialog.selectMethodByName(UString("LZMA")));
  auto format = dialog.findChild<QComboBox*>("format");
  auto update = dialog.findChild<QComboBox*>("updateMode");
  auto headers = dialog.findChild<QCheckBox*>("encryptHeaders");
  auto password = dialog.findChild<QLineEdit*>("password1");
  auto confirmation = dialog.findChild<QLineEdit*>("password2");
  auto show = dialog.findChild<QCheckBox*>("showPassword");
  auto deletion = dialog.findChild<QCheckBox*>("deleteAfter");
  auto buttons = dialog.findChild<QDialogButtonBox*>();
  REQUIRE(format && update && headers && password && confirmation && show && deletion && buttons);
  REQUIRE(!deletion->isChecked());
  REQUIRE(headers->isEnabled());
  REQUIRE(dialog.selectFormatByName(UString("zip")));
  REQUIRE(!headers->isEnabled());
  REQUIRE(dialog.selectMethodByName(UString("BZip2")));
  REQUIRE(dialog.selectFormatByName(UString("7z")));
  password->setText("test-only");
  confirmation->setText("test-only");
  headers->setChecked(true);
  dialog.syncInfoFromWidgets();
  REQUIRE(dialog.Info.EncryptHeaders);
  REQUIRE(!dialog.Info.Password.IsEmpty());
  REQUIRE(password->echoMode() == QLineEdit::Password);
  show->setChecked(true);
  REQUIRE(password->echoMode() == QLineEdit::Normal);
  show->setChecked(false);
  dialog.show();
  REQUIRE(QTest::qWaitForWindowExposed(&dialog));
  QTest::qWait(150);
  REQUIRE(format->mapTo(&dialog, QPoint()).x() < update->mapTo(&dialog, QPoint()).x());
  REQUIRE(buttons->visibleRegion().boundingRect().height() >= buttons->height());
  // Options is the real modal subdialog: close it through its Cancel action.
  auto options = dialog.findChild<QPushButton*>("optionsButton");
  REQUIRE(options);
  bool opened = false;
  QTimer::singleShot(100, [&]() {
    auto modal = qobject_cast<QDialog*>(QApplication::activeModalWidget());
    if (modal && modal != &dialog) { opened = true; modal->reject(); }
  });
  QTest::mouseClick(options, Qt::LeftButton);
  REQUIRE(opened);
  QString output = qEnvironmentVariable("TEST_SCREENSHOT");
  if (!output.isEmpty()) REQUIRE(dialog.grab().save(output));
  // A small screen remains usable: scrolling keeps all options reachable.
  dialog.resize(640,400);
  QTest::qWait(30);
  REQUIRE(buttons->isVisible());
  QTest::mouseClick(buttons->button(QDialogButtonBox::Cancel), Qt::LeftButton);
  REQUIRE(dialog.result() == QDialog::Rejected);
  QtExtractDialog extraction;
  extraction.ArcPath = UString(L"reference.7z");
  extraction.DirPath = UString(L"/tmp/7zqt-ui/result");
  extraction.fillFromState();
  auto extractPath = extraction.findChild<QComboBox*>("extractPath");
  auto extractMode = extraction.findChild<QComboBox*>("extractPathMode");
  auto overwrite = extraction.findChild<QComboBox*>("extractOverwriteMode");
  auto extractPassword = extraction.findChild<QLineEdit*>("extractPassword");
  auto split = extraction.findChild<QCheckBox*>("extractSplitDestination");
  auto subfolder = extraction.findChild<QLineEdit*>("extractSubfolder");
  auto extractButtons = extraction.findChild<QDialogButtonBox*>("extractButtons");
  REQUIRE(extractPath && extractMode && overwrite && extractPassword && split && subfolder && extractButtons);
  REQUIRE(extractButtons->button(QDialogButtonBox::Help));
  extraction.show();
  REQUIRE(QTest::qWaitForWindowExposed(&extraction));
  REQUIRE(extractMode->mapTo(&extraction,QPoint()).x() < extractPassword->mapTo(&extraction,QPoint()).x());
  REQUIRE(extractPath->width() > extractMode->width());
  split->setChecked(true);
  extractPath->setCurrentIndex(-1);
  extractPath->setEditText("/tmp/7zqt-ui");
  subfolder->setText("result");
  extractPassword->setText("test-only");
  QString extractShot = qEnvironmentVariable("TEST_EXTRACT_SCREENSHOT");
  if (!extractShot.isEmpty()) REQUIRE(extraction.grab().save(extractShot));
  QTest::mouseClick(extractButtons->button(QDialogButtonBox::Ok),Qt::LeftButton);
  REQUIRE(extraction.result() == QDialog::Accepted);
  REQUIRE(extraction.DirPath.IsEqualTo("/tmp/7zqt-ui/result/"));
  REQUIRE(extraction.Password.IsEqualTo("test-only"));
  printf("PASS real extraction dialog: two columns, destination and password readback, Help control\n");
  // Exercise the actual engine callback crossing worker -> GUI, with an
  // interactive memory prompt. Cancel returns E_ABORT to the blocked worker.
  QtMemDialog prompt;
  QtProgressDialog progress;
  progress.DisableUserQuestions = false;
  auto messages = progress.findChild<QListWidget*>("progressMessages");
  auto emptyArea = progress.findChild<QWidget*>("progressEmptyMessageArea");
  auto progressFile = progress.findChild<QLabel*>("progressFileName");
  auto progressBar = progress.findChild<QProgressBar*>("progressBar");
  REQUIRE(messages && emptyArea && progressFile && progressBar);
  progress.show();
  REQUIRE(QTest::qWaitForWindowExposed(&progress));
  REQUIRE(!messages->isVisible() && emptyArea->isVisible());
  REQUIRE(progressBar->y() > progressFile->y());
  progress.Sync.AddError_Message(L"Expected UI regression diagnostic");
  for (int i=0;i<150 && !messages->isVisible();++i) QTest::qWait(10);
  REQUIRE(messages->isVisible() && !emptyArea->isVisible());
  REQUIRE(messages->count() == 1);
  progress.hide();
  printf("PASS progress layout: empty frame hidden, real sync diagnostic visible\n");
  auto *callback = new QtExtractCallback;
  CMyComPtr<IFolderArchiveExtractCallback> hold = callback;
  callback->MemPrompt = &prompt;
  callback->ProgressDialog = &progress;
  std::atomic<bool> completed{false};
  HRESULT memoryResult = S_OK;
  UInt32 answer = 0;
  UInt64 allowed = (UInt64)1 << 30;
  bool memoryPromptOpened = false;
  QTimer::singleShot(100, [&]() {
    auto *modal = qobject_cast<QDialog*>(QApplication::activeModalWidget());
    if (modal) { memoryPromptOpened = true; modal->reject(); }
  });
  std::thread worker([&]() {
    memoryResult = static_cast<IArchiveRequestMemoryUseCallback*>(callback)->RequestMemoryUse(
        NRequestMemoryUseFlags::k_AllowedSize_WasForced | NRequestMemoryUseFlags::k_NoErrorMessage,
        0, 0, nullptr, (UInt64)8 << 30, &allowed, &answer);
    completed.store(true);
  });
  for (int i = 0; i < 500 && !completed.load(); ++i) QTest::qWait(10);
  if (!completed.load()) { fprintf(stderr, "FAIL memory callback deadlocked\n"); std::quick_exit(1); }
  worker.join();
  REQUIRE(memoryPromptOpened);
  REQUIRE(memoryResult == E_ABORT);
  REQUIRE(answer & NRequestMemoryAnswerFlags::k_Stop);
  printf("PASS real worker/GUI memory prompt cancellation\n");
  printf("PASS real Qt dialog: format/method cascade, encryption, options, 2 columns, cancel; platform=%s scale=%s language=%s\n",
      qPrintable(QGuiApplication::platformName()), qgetenv("QT_SCALE_FACTOR").constData(), qgetenv("TEST_LANGUAGE").constData());
  return 0;
}
