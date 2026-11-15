#include <QtWidgets/QApplication>
#include <QtGui/QScreen>
#include <QtGui/QPixmap>
int main(int argc, char** argv) {
  QApplication app(argc,argv);
  if(argc!=3) return 2;
  bool ok=false; auto id=QString::fromLocal8Bit(argv[1]).toULongLong(&ok);
  if(!ok) return 2;
  return app.primaryScreen()->grabWindow(id).save(QString::fromLocal8Bit(argv[2]))?0:1;
}
