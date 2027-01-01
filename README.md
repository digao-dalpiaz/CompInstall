![Preview](images/app_preview.gif)

# Component Installer

## A Delphi utility for automatically installing component packages in the IDE

[![ko-fi](https://ko-fi.com/img/githubbutton_sm.svg)](https://ko-fi.com/C0C53LVFN)

- [What's New](#whats-new)
- [Description](#description)
- [Features](#features)
- [How to use](#how-to-use)
- [CompInstall.ini structure](#compinstallini-structure)

## What's New

- 01/01/2027 (Version 3.0)

  - Added support for Delphi 13 Florence.
  - Added package compilation targets for Win64 Modern, Linux 64-bit, Android 32-bit and 64-bit, iOS 64-bit, and macOS 64-bit.
  - Added INI version 3 with a `Platforms` setting and kept compatibility with older INI versions.
  - Added an optional package-level `DelphiVersions` setting to limit a package to specific Delphi versions.
  - Removed the `Packages` setting; package sections are detected automatically by their `P_` prefix.

- 02/20/2024 (Version 2.6)

  - Added support for Delphi 12.
  - Added the `IniVersion`, `OutputPath`, and package `Path` settings.
  - Added support for subfolders in `PublishFiles` paths.
  - GitHub updates now remove existing files and subfolders before extracting the update.
  - Added a check for unsupported compilers.

<details>
  <summary>Click to view the full changelog</summary>

- 09/12/2021 (Version 2.5)

  - Added support for Delphi 11.

- 03/25/2021 (Version 2.4)

  - Changed GitHub auto-update to preserve `CompInstall.exe` and `CompInstall.ini` while replacing the other visible contents of the component folder with files from the latest release.
  - Removed the GitHub auto-update backup feature.

- 02/01/2021 (Version 2.3)

  - Fixed the creation of subfolders when extracting files during a GitHub update.
  - Added a backup folder for GitHub updates. The current folder is renamed with the date and time.

- 12/18/2020 (Version 2.2)

  - Fixed the `rsvars.bat` call when Delphi is installed in a path containing spaces.

- 10/31/2020 (Version 2.1)

  - Added support for Delphi 10.4 Sydney.
  - Added a check that the 64-bit Delphi compiler exists when 64-bit compilation is enabled.

- 10/26/2020 (Version 2.0)

  - Moved the compilation process to a thread.
  - Added GitHub auto-update support.

- 05/03/2020 (Version 1.2)

  - Fixed BPL registration. Delphi XE5 and earlier use the `RAD Studio` public folder instead of `Embarcadero\Studio`.

- 02/15/2019 (Version 1.1)

  - Removed the `Allow64bit` setting from the `[General]` section. The app now detects it in package settings.

</details>

## Description

This app helps you distribute Delphi components by automating the steps needed to compile and install component packages in the IDE. It is intended for components distributed with their source code.

If the component is hosted on GitHub, you can also specify its repository. When the app starts, it checks the repository's latest release and offers to update the component files when the release version differs from the configured version.

## Features

- Detects supported Delphi versions installed on the computer and lets you choose an IDE.
- Compiles packages and generates BPL files.
- Registers design-time packages with the IDE.
- Adds component output folders to the Delphi Library Path.
- Copies specified resource files, such as DFM and RES files, to the output folder.
- Checks for component updates on GitHub.
- Supports package compilation for the selected Windows, Linux, Android, iOS, and macOS targets available in the chosen Delphi version.

## How to use

Create an INI file named **CompInstall.ini** and add the settings described below.

Place **CompInstall.exe** and **CompInstall.ini** in your component's root folder, then run the app.

> Note: The app requires MSBuild. It looks for MSBuild installed with the .NET Framework.

## CompInstall.ini structure

**`[Template]` section**

`IniVersion` (required) = The version of the INI structure. The current version is `3`.

> If `IniVersion` is greater than the version supported by the app, the app displays an error and stops loading the configuration.

**`[General]` section**

`Name` (required) = The component name shown in the installer and used when registering design-time packages with Delphi.

`Version` (required) = The component version shown in the installer and compared with the latest GitHub release when auto-update is enabled.

`DelphiVersions` (required) = A semicolon-separated list of Delphi versions supported by the component. The installer shows versions that are both listed here and detected on the computer.

> Supported values: `2005;2006;2007;2009;2010;XE;XE2;XE3;XE4;XE5;XE6;XE7;XE8;10;10.1;10.2;10.3;10.4;11;12;13`

`AddLibrary` (optional) = `0` or `1`. Set to `1` to add the component's output folders to the Delphi Library Path.

`OutputPath` (optional) = A path, relative to the component root folder, where compiled files are stored. It should match the output path configured in the package projects. You can use `{PLATFORM}` and `{CONFIG}`. The default is `{PLATFORM}\{CONFIG}`; `{CONFIG}` is always `Release`.

**Package settings**

Add a section for each package, in the required build order. The installer detects package sections by the `P_` prefix. Do not include file extensions in section names. For example:

`[P_MyPackage]`

`Path` (optional) = A path, relative to the component root folder, that contains the package project. If omitted, the package project must be in the component root folder.

`DelphiVersions` (optional) = A semicolon-separated list of Delphi versions supported by this package, using the same values as `[General] DelphiVersions`. When omitted, the package is used for every configured Delphi version. For example, `DelphiVersions=11;12;13` limits the package to Delphi 11, 12, and 13.

`Platforms` (required) = A semicolon-separated list of targets supported by this package. Use `win32`, `win64`, `win64modern`, `linux64`, `android32`, `android64`, `ios64`, and/or `macos64`. The installer enables and checks a target when at least one package lists that platform. Targets not listed by any package remain visible but disabled. A selected target still requires its compiler/platform support to be installed in Delphi.

`PublishFiles` (optional) = A semicolon-separated list of files, relative to the component root folder, to copy to the output folder. This is usually used for runtime DFM files and resource files. Files are copied by filename, so files with the same name will overwrite one another.

`Install` (optional) = `0` or `1`. Set to `1` for a design-time package that should be registered with the Delphi IDE.

> Note: The app always builds packages using the **Release** configuration.

**`[GitHub]` section**

`Repository` (optional) = A GitHub repository in the format `account/repository`. When the app starts, it checks the repository's latest release. If its version differs from the configured `Version`, the app asks whether to update the component files.

### Example

This example configures two packages: `DamPackage` and `DamDesignPackage`. The design-time package is registered with the IDE. The runtime package publishes a DFM file and a resource file to the output folder.

```ini
[Template]
IniVersion=3

[General]
Name=Dam Component
Version=1.0
DelphiVersions=XE2;XE3;XE4;XE5;XE6;XE7;XE8;10;10.1;10.2;10.3;10.4;11;12;13
AddLibrary=1
OutputPath=Library\{PLATFORM}\{CONFIG}

[P_DamPackage]
Path=Source\Code
Platforms=win32;win64
PublishFiles=DamDialog.dfm;Resources\Dam_Resource.res

[P_DamDesignPackage]
Platforms=win32;win64
Install=1
```

**Find more examples in the `CompInstall.ini` files in my Delphi component repositories on GitHub.**
