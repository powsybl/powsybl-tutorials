/*
 * Copyright (c) 2018, RTE (http://www.rte-france.com)
 * This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/.
 */

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.stream.Stream;

public final class SmokeTest {
    private static final boolean WINDOWS = System.getProperty("os.name").toLowerCase(Locale.ROOT).startsWith("windows");

    private SmokeTest() {
    }

    public static void main(String[] args) throws IOException, InterruptedException {
        if (args.length != 1) {
            throw new IllegalArgumentException("Expected the itools-packager module directory as the only argument");
        }

        Path moduleDir = Path.of(args[0]).toAbsolutePath().normalize();
        Path rootDir = moduleDir.getParent();
        if (rootDir == null) {
            throw new IllegalArgumentException("Cannot determine the repository root from " + moduleDir);
        }

        Path networkFile = rootDir.resolve("security-analysis/src/main/resources/network.xiidm");
        Path groovyScripts = rootDir.resolve("groovy-modifications/src/main/groovy/com/powsybl/tutorials/groovy_modifications");
        Path launcher = moduleDir.resolve("target/powsybl/bin/itools" + (WINDOWS ? ".bat" : ""));
        Path launcherCommand = rootDir.relativize(launcher);

        List<String> packageArguments = List.of(
                "--file", rootDir.resolve("pom.xml").toString(),
                "--projects", "itools-packager",
                "--also-make",
                "--activate-profiles", "smoke-test",
                "package");
        run(command(WINDOWS ? "mvn.cmd" : "mvn", packageArguments), rootDir);

        if (!Files.isRegularFile(launcher)) {
            throw new IllegalStateException("Packaged iTools launcher was not created: " + launcher);
        }
        run(command(launcherCommand.toString(), List.of("plugins-info")), rootDir);
        run(command(launcherCommand.toString(), List.of("count-network-lines", "--case-file", networkFile.toString())), rootDir);

        List<Path> scripts;
        try (Stream<Path> files = Files.list(groovyScripts)) {
            scripts = files.filter(path -> path.getFileName().toString().endsWith(".groovy"))
                    .sorted(Comparator.comparing(path -> path.getFileName().toString()))
                    .toList();
        }
        if (scripts.isEmpty()) {
            throw new IllegalStateException("No Groovy tutorial scripts found in " + groovyScripts);
        }
        for (Path script : scripts) {
            run(command(launcherCommand.toString(), List.of("run-script", "--file", script.toString())), rootDir);
        }
    }

    private static List<String> command(String executable, List<String> arguments) {
        if (!WINDOWS) {
            List<String> command = new ArrayList<>();
            command.add(executable);
            command.addAll(arguments);
            return command;
        }

        List<String> batchArguments = new ArrayList<>();
        batchArguments.add("call");
        batchArguments.add(quoteForCmd(executable));
        arguments.stream().map(SmokeTest::quoteForCmd).forEach(batchArguments::add);
        String commandLine = String.join(" ", batchArguments);
        String commandShell = System.getenv().getOrDefault("ComSpec", "cmd.exe");
        return List.of(commandShell, "/d", "/s", "/c", "\"" + commandLine + "\"");
    }

    private static String quoteForCmd(String argument) {
        if (argument.indexOf('"') >= 0) {
            throw new IllegalArgumentException("Windows batch arguments cannot contain a double quote: " + argument);
        }
        return "\"" + argument + "\"";
    }

    private static void run(List<String> command, Path workingDirectory) throws IOException, InterruptedException {
        System.out.println("Running: " + String.join(" ", command));
        int exitCode;
        try {
            exitCode = new ProcessBuilder(command)
                    .directory(workingDirectory.toFile())
                    .inheritIO()
                    .start()
                    .waitFor();
        } catch (IOException e) {
            System.err.println("Failed to start command: " + String.join(" ", command));
            throw e;
        }
        if (exitCode != 0) {
            System.err.println("Failed with exit status " + exitCode + ": " + String.join(" ", command));
            throw new IllegalStateException("Smoke-test command failed");
        }
    }
}