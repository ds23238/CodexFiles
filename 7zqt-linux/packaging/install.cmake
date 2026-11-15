# Included only when the Linux resources repository is provided to CMake.
install(DIRECTORY "${SEVENZIP_LINUX_RESOURCES}/integration/"
  DESTINATION "${CMAKE_INSTALL_DATADIR}/7zqt/integration"
  FILES_MATCHING PATTERN "*.py" PATTERN "*.svg")
install(FILES "${SEVENZIP_LINUX_RESOURCES}/packaging/org.7zqt.linux.desktop"
  DESTINATION "${CMAKE_INSTALL_DATADIR}/applications")
install(FILES "${SEVENZIP_LINUX_RESOURCES}/integration/7zqt.svg"
  DESTINATION "${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps"
  RENAME org.7zqt.linux.svg)
install(DIRECTORY "${SEVENZIP_LINUX_RESOURCES}/LICENSES/"
  DESTINATION "${CMAKE_INSTALL_DATADIR}/doc/7zqt/licenses")
install(FILES "${SEVENZIP_LINUX_RESOURCES}/LICENSE_NOTICES.md"
              "${SEVENZIP_LINUX_RESOURCES}/upstream.lock"
  DESTINATION "${CMAKE_INSTALL_DATADIR}/doc/7zqt")
file(RELATIVE_PATH SEVENZIP_INTEGRATION_RELATIVE "${CMAKE_INSTALL_FULL_BINDIR}"
  "${CMAKE_INSTALL_FULL_DATADIR}/7zqt/integration")
configure_file("${SEVENZIP_LINUX_RESOURCES}/packaging/7zqt-integrate.in"
  "${CMAKE_BINARY_DIR}/7zqt-integrate" @ONLY)
install(PROGRAMS "${CMAKE_BINARY_DIR}/7zqt-integrate"
  DESTINATION "${CMAKE_INSTALL_BINDIR}")
