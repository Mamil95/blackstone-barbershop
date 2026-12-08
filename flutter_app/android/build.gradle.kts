allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDirectory = rootProject.layout.projectDirectory.dir("../build")
rootProject.layout.buildDirectory.set(newBuildDirectory)

subprojects {
    layout.buildDirectory.set(newBuildDirectory.dir(project.name))
    evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}