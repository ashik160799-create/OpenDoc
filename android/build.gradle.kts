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
    if (project.name == "app") {
        val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
        project.layout.buildDirectory.value(newSubprojectBuildDir)
    } else {
        // Explicitly force external plugins to use their own local build directory
        // to avoid inheriting the root project's C: drive build path.
        project.layout.buildDirectory.value(project.layout.projectDirectory.dir("build"))
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}



tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
    delete("C:/play/All Document Viewer App/build") // Explicitly delete global build dir
}
