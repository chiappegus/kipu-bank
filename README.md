KipuBank - Tu Banco en la Blockchain
¿Qué es KipuBank?

KipuBank es un contrato inteligente que funciona como un banco digital descentralizado. Permite a los usuarios guardar su ETH de forma segura en la blockchain, con límites de retiro y capacidad controlada. Es como tener una cuenta de ahorros tradicional, pero con la transparencia y seguridad de la tecnología blockchain.
 Características principales:

    ✅ Depositar ETH de forma segura

    ✅ Retirar fondos con límites establecidos

    ✅ Consultar saldos en cualquier momento

    ✅ Seguimiento de transacciones con eventos

    ✅ Capacidad controlada del banco

 Despliegue del Contrato
Requisitos previos:

    Tener MetaMask instalado

    Tener ETH para gas fees

    Usar Remix IDE o Hardhat

Pasos para desplegar:

    Compila el contrato en Remix IDE

    En la pestaña "Deploy & Run Transactions":

        Selecciona "KipuBank" en el dropdown de contratos

        En "Deploy", ingresa dos parámetros:

            _limiteRetiro: Límite máximo que se puede retirar (ej: 1000000000000000000 para 1 ETH)

            _bankCap: Capacidad total del banco (ej: 10000000000000000000 para 10 ETH)

    Haz click en "Transact" y confirma en MetaMask

¡Y listo! Tu banco estará desplegado en la blockchain. 


Cómo Interactuar con el Contrato
 depositar()

    Qué hace: Guarda ETH en tu cuenta bancaria

    Cómo usarlo:

        Pones la cantidad de ETH en el campo "VALUE"

        Ejecutas la función depositar()

 retirar(_cantidad)

    Qué hace: Saca dinero de tu cuenta

    Parámetro: _cantidad - cuánto quieres retirar (en wei)

 miSaldo()

    Qué hace: Te muestra cuánto dinero tienes guardado

 capacidadDisponible()

    Qué hace: Indica cuánto espacio queda en el banco

 estadisticasBanco()

    Qué hace: Muestra un reporte completo del banco

 estadisticasTransacciones()

    Qué hace: Cuenta cuántos depósitos y retiros se han hecho