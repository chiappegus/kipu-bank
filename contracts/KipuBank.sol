// SPDX-License-Identifier: MIT
pragma solidity >0.8.24;

contract KipuBank {
    /// @notice Se activa cuando intentas hacer una operación con cantidad cero
    /// @dev Como decir "no puedes retirar 0 pesos del banco"
    error CantidadInvalida();
    
    /// @notice Se activa cuando quieres retirar más de lo permitido
    /// @dev Es como si el cajero te dijera "no puedes sacar tanto de una sola vez"
    error LimiteDeRetiroExcedido();
    
    /// @notice Se activa cuando no tienes suficiente saldo para retirar
    /// @dev Como cuando tu cuenta bancaria no tiene suficiente dinero
    error FondosInsuficientes();
    
    /// @notice Se activa cuando el banco ya está lleno y no acepta más depósitos
    /// @dev Imagina que las bóvedas del banco ya no tienen espacio para más dinero
    error CapacidadBancoExcedida();

    // Eventos para depósitos y retiros
    event DepositoExitoso(address indexed usuario, uint256 cantidad, bool enETH);
    event RetiroExitoso(address indexed usuario, uint256 cantidad);

    /// @notice Límite máximo que puedes retirar en una sola transacción
    /// @dev Es como el límite diario de tu tarjeta de débito
    uint256 public immutable LIMITE_RETIRO;
    
    /// @notice Capacidad máxima total que puede guardar el banco
    /// @dev Representa cuánto dinero cabría en todas las bóvedas juntas
    uint256 public immutable bankCap;
    
    /// @notice Registro de cuánto dinero tiene cada persona en el banco
    /// @dev Como el sistema contable que lleva tu saldo personal
    mapping(address => uint256) public bovedasPersonales;
    
    /// @notice Suma total de todo el dinero guardado en el banco
    /// @dev Sería el "total de activos" que tiene el banco en sus bóvedas
    uint256 public totalDepositado;
    
    /// @notice Cuenta cuántos depósitos se han hecho en total
    /// @dev Como un contador que lleva la cuenta de cada vez que alguien deposita
    uint256 public totalDepositos;
    
    /// @notice Cuenta cuántos retiros se han hecho en total  
    /// @dev Lleva la cuenta de cada vez que alguien saca dinero del banco
    uint256 public totalRetiros;

    /// @notice Crea un nuevo banco con límites específicos
    /// @param _limiteRetiro Máximo que se puede retirar de una vez
    /// @param _bankCap Capacidad total del banco
    /// @dev Es como abrir un nuevo banco y decidir sus reglas básicas
    constructor(uint256 _limiteRetiro, uint256 _bankCap) {
        LIMITE_RETIRO = _limiteRetiro;
        bankCap = _bankCap;
    }

    /// @notice Función interna que actualiza los contadores de transacciones
    /// @param esDeposito True si es depósito, False si es retiro
    /// @dev Es como el empleado del banco que anota cada operación en el libro mayor
    function _actualizarContador(bool esDeposito) private {
        if (esDeposito) {
            totalDepositos++;
        } else {
            totalRetiros++;
        }
    }

    /// @notice Deposita ETH en tu cuenta bancaria
    /// @dev Es como llevar dinero en efectivo al banco y guardarlo en tu cuenta
    /// @dev IMPORTANTE: Debes enviar ETH en el campo "VALUE" de la transacción
    function depositar() external payable {
        require(msg.value > 0, "Debes enviar ETH");

        if (totalDepositado + msg.value > bankCap) {
            revert CapacidadBancoExcedida();
        }

        bovedasPersonales[msg.sender] += msg.value;
        totalDepositado += msg.value;
        
        _actualizarContador(true);
        emit DepositoExitoso(msg.sender, msg.value, true);
    }

    /// @notice Función especial que recibe ETH cuando se envía directamente al contrato
    /// @dev Es como el buzón del banco donde puedes dejar dinero sin llenar formularios
    receive() external payable {
        require(msg.value > 0, "Debes enviar ETH");

        if (totalDepositado + msg.value > bankCap) {
            revert CapacidadBancoExcedida();
        }

        bovedasPersonales[msg.sender] += msg.value;
        totalDepositado += msg.value;
        
        _actualizarContador(true);
        emit DepositoExitoso(msg.sender, msg.value, true);
    }

    /// @notice Retira dinero de tu cuenta bancaria
    /// @param _cantidad Cuánto dinero quieres retirar
    /// @dev Es como ir al cajero automático a sacar dinero de tu cuenta
    function retirar(uint256 _cantidad) external {
        if (_cantidad == 0) revert CantidadInvalida();
        if (_cantidad > LIMITE_RETIRO) revert LimiteDeRetiroExcedido();
        if (bovedasPersonales[msg.sender] < _cantidad)
            revert FondosInsuficientes();

        bovedasPersonales[msg.sender] -= _cantidad;
        totalDepositado -= _cantidad;
        
        (bool enviado, ) = msg.sender.call{value: _cantidad}("");
        require(enviado, "Transferencia fallida");
        
        _actualizarContador(false);
        emit RetiroExitoso(msg.sender, _cantidad);
    }

    /// @notice Consulta cuánto dinero tienes en tu cuenta
    /// @return Tu saldo actual en wei
    /// @dev Es como revisar tu app bancaria para ver cuánto dinero tienes
    function miSaldo() external view returns (uint256) {
        return bovedasPersonales[msg.sender];
    }

    /// @notice Ve cuánto espacio libre queda en el banco
    /// @return Cantidad de ETH que aún se puede depositar
    /// @dev Te dice cuánto más dinero cabría en las bóvedas del banco
    function capacidadDisponible() external view returns (uint256) {
        return bankCap - totalDepositado;
    }

    /// @notice Obtiene un reporte completo del estado del banco
    /// @return limiteRetiro Límite máximo por retiro
    /// @return capacidadMaxima Capacidad total del banco  
    /// @return totalActual Dinero total depositado
    /// @return espacioDisponible Espacio que queda disponible
    /// @dev Es como el reporte financiero trimestral del banco
    function estadisticasBanco()
        external
        view
        returns (
            uint256 limiteRetiro,
            uint256 capacidadMaxima,
            uint256 totalActual,
            uint256 espacioDisponible
        )
    {
        return (
            LIMITE_RETIRO,
            bankCap,
            totalDepositado,
            bankCap - totalDepositado
        );
    }
    
    /// @notice Ve cuántas transacciones se han realizado en total
    /// @return depositosTotales Número total de depósitos
    /// @return retirosTotales Número total de retiros  
    /// @return totalTransacciones Suma de todas las transacciones
    /// @dev Es como el contador de clientes que pasaron por el banco hoy
    function estadisticasTransacciones() 
        external 
        view 
        returns (
            uint256 depositosTotales,
            uint256 retirosTotales,
            uint256 totalTransacciones
        ) 
    {
        return (
            totalDepositos,
            totalRetiros,
            totalDepositos + totalRetiros
        );
    }
}