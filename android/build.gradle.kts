allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    // Keep external pub-cache plugins on their own drive root so AGP tasks
    // (such as generateDebugUnitTestConfig on Windows) do not fail with
    // "this and base files have different roots".
    val projectRoot = project.projectDir.toPath().toAbsolutePath().normalize().root
    val buildRoot = newBuildDir.asFile.toPath().toAbsolutePath().normalize().root
    if (projectRoot == buildRoot) {
        val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
        project.layout.buildDirectory.value(newSubprojectBuildDir)
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
