# Build the Android demo without installing Flutter locally

This archive contains the original v0.1.0 source and an unexecuted GitHub Actions workflow. It does not contain an APK. A GitHub account, enabled Actions and available runner quota are required. No REDCap credentials or research data are needed in the repository.

1. Extract this ZIP. Create a new private GitHub repository (initialize it with a README if desired).
2. Upload the contents of this folder to the repository root, including lib/, test/, pubspec.yaml and .github/workflows/build-apk.yml. If the hidden .github folder was not uploaded, use Add file > Create new file, enter `.github/workflows/build-apk.yml`, paste the contents of the supplied workflow, and commit it.
3. Open Actions > Build REDCap workspace demo APK > Run workflow. Select the default branch. If Actions are disabled, enable them in repository settings as permitted by your organization.
4. After the run succeeds, open that run and download the artifact REDCap_Workspace_v0.1.0_demo_APK. Extract the downloaded artifact ZIP to obtain REDCap_Workspace_v0.1.0_demo.apk.
5. Transfer to an Android test device and open the APK. Android may require allowing installation from that file source; only do so for this trusted build. Disable the permission afterwards.

The APK is debug-signed, intended for synthetic data and not suitable for production. Live upload, desktop authentication and real background synchronization are not implemented. The workflow runs Flutter analysis and tests before building, but has not been executed in the ChatGPT environment. If it fails, inspect the build log; no successful APK is claimed until the job completes. No emulator or real server test is performed by this workflow.
