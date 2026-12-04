import com.powsybl.iidm.modification.topology.RemoveFeederBayBuilder
import com.powsybl.iidm.network.test.FourSubstationsNodeBreakerWithExtensionsFactory

// Load network
network = FourSubstationsNodeBreakerWithExtensionsFactory.create()

// Create network modification to add line
modification = new RemoveFeederBayBuilder()
        .withConnectableId('LD2')
        .build()

// Apply modification
modification.apply(network)

// Export network
outputFile = new File(System.getProperty("java.io.tmpdir"), "node_breaker_without_ld2.xiidm")
saveNetwork("XIIDM", network, null, outputFile.absolutePath)