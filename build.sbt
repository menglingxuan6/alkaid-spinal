ThisBuild / scalaVersion := "2.13.14"

name := "alkaid-spinal"
version := "0.1"

libraryDependencies ++= Seq(
  "com.github.spinalhdl" %% "spinalhdl-core" % "1.12.3",
  "com.github.spinalhdl" %% "spinalhdl-lib" % "1.12.3",
  "com.github.spinalhdl" %% "spinalhdl-sim" % "1.12.3",
  compilerPlugin("com.github.spinalhdl" %% "spinalhdl-idsl-plugin" % "1.12.3")
)

Compile / scalacOptions ++= Seq("-deprecation", "-feature")
