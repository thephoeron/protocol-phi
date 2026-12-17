;; Copyright (c) 2022, "the Phoeron" Colin J.E. Lupton <thephoeron@protonmail.com>
;; Released under the MIT License. See protocol-phi/LICENSE for more information.

(in-package :protocol-phi)

;;;; === [[ :: QUANTUM FUNCTORS :: ]] ===================================================================================================================== ;;;;

(defgeneric adjoint (quantum-function &rest args)
  (:documentation
    "The ADJOINT Quantum Functor, a composable, higher-order function over Quantum Operators which returns the Adjoint quantum operator for QUANTUM-FUNCTION argument."))

(defgeneric controlled (quantum-function &rest args)
  (:documentation
    "The CONTROLLED Quantum Functor, a composable, higher-order function over Quantum Operators which returns an n-ary Controlled quantum operator for the QUANTUM-FUNCTION argument."))

(defgeneric hermitian (quantum-function &rest args)
  (:documentation "The HERMITIAN Quantum Functor, a composable, higher-order function over Quantum Funcallables which returns the Hermitian variant of the QUANTUM-FUNCTION argument."))

(defgeneric quantum-chaotic (quantum-function &rest args)
  (:documentation "The QUANTUM-CHAOTIC Quantum Functor, a composable, higher-order function over Quantum Funcallables which returns the Quantum-Chaotic variant of the QUANTUM-FUNCTION argument."))

(defgeneric doubled (quantum-function &rest args)
  (:documentation "The DOUBLED Quantum Functor, a composable, higher-order function over Quantum Funcallables which returns the Doubled variant of the QUANTUM-FUNCTION argument."))

(defgeneric double-controlled (quantum-function &rest args)
  (:documentation "The DOUBLE-CONTROLLED Quantum Functor, a composable, higher-order function over Quantum Funcallables which returns the Double-Controlled variant of the QUANTUM-FUNCTION argument."))

(defgeneric controlled-adjoint (quantum-function &rest args)
  (:documentation "The CONTROLLED-ADJOINT Quantum Functor, a composable, higher-order function over Quantum Funcallables which returns the Controlled-Adjoint variant of the QUANTUM-FUNCTION argument."))

;;;; ------------------------------------------------------------------------------------------------------------------------------------------------------ ;;;;
;;;; === QUANTUM OPERATORS ================================================================================================================================ ;;;;

;;;; === [[ :: UNIVERSAL PARAMETERIZED UNITARY QUANTUM OPERATOR :: ]] ===================================================================================== ;;;;

(defgeneric U (quantum-system qubit theta phi lamda)
  (:documentation "U Gate: Universal Parameterized Unitary Quantum Operator."))

(defgeneric unitary (quantum-system qubit theta phi lamda)
  (:documentation "Alternate name for Quantum Operator #'U. Its method on QUANTUM-SYSTEM passes its arguments on to #'U."))

;;;; === [[ :: PAULI-X GATE (aka, QUANTUM-NOT GATE) :: ]] ================================================================================================= ;;;;

(defgeneric pauli-x (quantum-system qubit)
  (:documentation "Pauli-X Gate (1-Qubit): also known as QNOT, the Quantum-NOT Gate."))

(defgeneric x (quantum-system qubit)
  (:documentation "Alternate name for Quantum Operator #'PAULI-X. Its method on QUANTUM-SYSTEM passes its arguments on to #'PAULI-X."))

(defgeneric qnot (quantum-system qubit)
  (:documentation "The 1-Qubit Quantum NOT gate; we redefine it in full here, primarily for the
   debugging advantages."))

(defgeneric quantum-not (quantum-system qubit)
  (:documentation "Alternate name for Quantum Operator #'QNOT. Its method on QUANTUM-SYSTEM passes its arguments on to #'QNOT."))

;;;; === [[ :: PAULI-Y GATE :: ]] ========================================================================================================================= ;;;;

(defgeneric pauli-y (quantum-system qubit)
  (:documentation "The 1-Qubit Pauli-Y Gate."))

(defgeneric y (quantum-system qubit)
  (:documentation "Alternate name for Quantum Operator #'PAULI-Y. Its method on QUANTUM-SYSTEM passes its arguments on to #'PAULI-Y."))

;;;; === [[ :: PAULI-Z GATE :: ]] ========================================================================================================================= ;;;;

(defgeneric pauli-z (quantum-system qubit)
  (:documentation "The 1-Qubit Pauli-Z Gate."))

(defgeneric z (quantum-system qubit)
  (:documentation "Alternate name for Quantum Operator #'PAULI-Z. Its method on QUANTUM-SYSTEM passes its arguments on to #'PAULI-Z."))

;;;; === [[ :: CNOT GATE :: ]] ============================================================================================================================ ;;;;

(defgeneric cnot (quantum-system qubit[0] qubit[1])
  (:documentation "Quantum Controlled-NOT gate"))

(defgeneric controlled-not (quantum-system qubit[0] qubit[1])
  (:documentation "Alternate name for Quantum Operator #'CNOT. Its method on QUANTUM-SYSTEM passes its arguments on to #'CNOT."))

;;;; === [[ :: Square-Root of NOT GATE :: ]] ============================================================================================================== ;;;;

(defgeneric square-root-of-not (quantum-system qubit)
  (:documentation "1-Qubit Quantum Square-Root-of-NOT gate"))

(defgeneric srn (quantum-system qubit)
  (:documentation "Alternate name for Quantum Operator #'SQUARE-ROOT-OF-NOT. Its method on QUANTUM-SYSTEM passes its arguments on to #'SQUARE-ROOT-OF-NOT."))

;;;; === [[ :: QUANTUM-NAND GATE :: ]] ==================================================================================================================== ;;;;

(defgeneric nand (quantum-system qubit[0] qubit[1] qubit[2])
  (:documentation "3-Qubit Quantum NAND gate"))

;;;; === [[ :: HADAMARD GATE :: ]] ======================================================================================================================== ;;;;

(defgeneric hadamard (quantum-system qubit)
  (:documentation "1-Qubit Quantum Hadamard gate"))

(defgeneric h (quantum-system qubit)
  (:documentation "Alternate name for Quantum Operator #'HADAMARD. Its method on QUANTUM-SYSTEM passes its arguments on to #'HADAMARD."))

;;;; === [[ :: QUANTUM U-THETA (1-Qubit Rotation) GATE :: ]] ============================================================================================== ;;;;

(defgeneric u-theta (quantum-system qubit theta)
  (:documentation "1-qubit Quantum U(theta) rotation gate"))

;;;; === [[ :: QUANTUM CONDITIONAL-PHASE GATE :: ]] ======================================================================================================= ;;;;

(defgeneric controlled-phase (quantum-system qubit[0] qubit[1] alpha)
  (:documentation "Quantum conditional/controlled phase gate"))

(defgeneric cphase (quantum-system qubit[0] qubit[1] alpha)
  (:documentation "Alternate name for Quantum Operator #'CONTROLLED-PHASE. Its method on QUANTUM-SYSTEM passes its arguments on to #'CONTROLLED-PHASE."))

;;;; === [[ :: QUANTUM U2 (Generalized Rotation) GATE :: ]] =============================================================================================== ;;;;

(defgeneric u2 (quantum-system qubit phi theta psi alpha)
  (:documentation "Quantum U2 (Generalized Rotation) gate."))

;;;; === [[ :: QUANTUM SWAP GATE :: ]] ==================================================================================================================== ;;;;

(defgeneric swap (quantum-system qubit[0] qubit[1])
  (:documentation "A quantum gate that swaps the amplitudes for the two specified qubits."))

;;;; === [[ :: PARAMETRIC UNITARY GATES :: ]] ============================================================================================================= ;;;;

(defgeneric id (quantum-system qubit)
  (:documentation "Quantum Identity Gate"))

(defgeneric u[0] (quantum-system qubit gamma)
  (:documentation "U[0] Gate. Parameter GAMMA is silently ignored. Some of the time... more or less... probably."))

(defgeneric u[1] (quantum-system qubit lamda)
  (:documentation "U[1] Gate."))

(defgeneric u[2] (quantum-system qubit phi lamda)
  (:documentation "U[2] Gate."))

(defgeneric u[3] (quantum-system qubit theta phi lamda)
  (:documentation "U[3] Gate."))

;;;; === [[ :: PARAMETRIC ROTATION GATES :: ]] ============================================================================================================ ;;;;

;;;; Phase shift: $R_{\phi}$

(defgeneric rotation (quantum-system qubit phi)
  (:documentation "R_{\\phi} Rotation Gate, a.k.a., phase-shift operator."))

;;;; Standard Rotations

(defgeneric r[x] (quantum-system qubit theta)
  (:documentation "X-Axis Bloch-Sphere Rotation Gate."))

(defgeneric r[y] (quantum-system qubit theta)
  (:documentation "Y-Axis Bloch-Sphere Rotation Gate."))

(defgeneric r[z] (quantum-system qubit phi)
  (:documentation "Z-Axis Bloch-Sphere Rotation Gate."))

;;;; T gate (pi/8)

(defgeneric t-gate (quantum-system qubit)
  (:documentation "T-Gate, a.k.a., Quantum Operator #'PI/8. Its method on QUANTUM-SYSTEM passes its arguments on to #'PI/8."))

(defgeneric pi/8 (quantum-system qubit)
  (:documentation "Quantum Operator {\\pi}/8, a.k.a., T-Gate."))

;;;; T^dagger (adjoint pi/8)

(defgeneric adjoint-pi/8 (quantum-system qubit)
  (:documentation "Alternate name for Quantum Operator #'T-DAGGER. Its method on QUANTUM-SYSTEM passes its arguments on to #'T-DAGGER."))

(defgeneric t-dagger (quantum-system qubit)
  (:documentation "T^{\\dagger}-Gate, a.k.a., the Adjoint of {\\pi}/8."))

(defgeneric tdg (quantum-system qubit)
  (:documentation "Alternate name for Quantum Operator #'T-DAGGER. Its method on QUANTUM-SYSTEM passes its arguments on to #'T-DAGGER."))

;;;; S gate (pi/4)

(defgeneric s-gate (quantum-system qubit)
  (:documentation "Alternate name for Quantum Operator #'PI/4. Its method on QUANTUM-SYSTEM passes its arguments on to #'PI/4."))

(defgeneric pi/4 (quantum-system qubit)
  (:documentation "S-Gate, a.k.a., the {\\pi}/4 Gate."))

;;;; S^dagger (adjoint pi/4)

(defgeneric sdg (quantum-system qubit)
  (:documentation "S^{\\dagger}-Gate, a.k.a., the Adjoint of {\\pi}/4."))

(defgeneric s-dagger (quantum-system qubit)
  (:documentation "Alternate name for Quantum Operator #'SDG. Its method on QUANTUM-SYSTEM passes its arguments on to #'SDG."))

(defgeneric adjoint-pi/4 (quantum-system qubit)
  (:documentation "Alternate name for Quantum Operator #'SDG. Its method on QUANTUM-SYSTEM passes its arguments on to #'SDG."))

;;;; Square root of Swap gate (√SWAP)

(defgeneric sqrt-swap (quantum-system qubit[0] qubit[1])
  (:documentation "Square-root of SWAP Gate."))

(defgeneric square-root-of-swap (quantum-system qubit[0] qubit[1])
  (:documentation "Alternate name for Quantum Operator #'SQRT-SWAP. Its method on QUANTUM-SYSTEM passes its arguments on to #'SQRT-SWAP."))

;;;; Controlled Pauli Gates (cX cY cZ)

(defgeneric controlled-pauli-x (quantum-system control target)
  (:documentation "Controlled Pauli-X quantum operator."))

(defgeneric cx (quantum-system control target)
  (:documentation "cX Gate, a.k.a., Quantum Operator #'CONTROLLED-PAULI-X. Its method on QUANTUM-SYSTEM passes its arguments on to #'CONTROLLED-PAULI-X."))

(defgeneric controlled-pauli-y (quantum-system control target)
  (:documentation "Controlled Pauli-Y quantum operator."))

(defgeneric cy (quantum-system control target)
  (:documentation "cY Gate, a.k.a., Quantum Operator #'CONTROLLED-PAULI-Y. Its method on QUANTUM-SYSTEM passes its arguments on to #'CONTROLLED-PAULI-Y."))

(defgeneric controlled-pauli-z (quantum-system control target)
  (:documentation "Controlled Pauli-Z quantum operator."))

(defgeneric cz (quantum-system control target)
  (:documentation "cZ Gate, a.k.a., Quantum Operator #'CONTROLLED-PAULI-Z. Its method on QUANTUM-SYSTEM passes its arguments on to #'CONTROLLED-PAULI-Z."))

;;;; Controlled Hadamard gate

(defgeneric controlled-hadamard (quantum-system control target)
  (:documentation "Controlled Hadamard quantum operator."))

(defgeneric ch (quantum-system control target)
  (:documentation "cH Gate, a.k.a., Quantum Operator #'CONTROLLED-HADAMARD. Its method on QUANTUM-SYSTEM passes its arguments on to #'CONTROLLED-HADAMARD."))

;;;; Toffoli (CCNOT) gate

(defgeneric toffoli (quantum-system qubit[0] qubit[1] qubit[2])
  (:documentation "Toffoli Gate"))

(defgeneric ccnot (quantum-system qubit[0] qubit[1] qubit[2])
  (:documentation "Doubly-Controlled NOT Gate, a.k.a., Toffoli Gate. Its method on QUANTUM-SYSTEM passes its arguments on to #'TOFFOLI."))

;;;; Fredkin (CSWAP) gate

(defgeneric fredkin (quantum-system qubit[0] qubit[1] qubit[2])
  (:documentation "Fredkin Gate"))

(defgeneric cswap (quantum-system qubit[0] qubit[1] qubit[2])
  (:documentation "Controlled SWAP Gate, a.k.a., Fredkin Gate. Its method on QUANTUM-SYSTEM passes its arguments on to #'FREDKIN."))

;;;; Ising (XX) gate

(defgeneric ising (quantum-system qubit[0] qubit[1] phi)
  (:documentation "Ising (XX) Gate."))

;;;; === [[ :: UNIVERSAL QUANTUM GATES :: ]] ============================================================================================================== ;;;;

;;;; Deutsch $D_{\theta}$ Gate:

(defgeneric d-theta (quantum-system qubit[0] qubit[1] qubit[2] theta)
  (:documentation "Deutsch D_{\\theta} Singly-Universal Quantum Gate."))

(defgeneric deutsch (quantum-system qubit[0] qubit[1] qubit[2] theta)
  (:documentation "Alternate name for Quantum Operator D-THETA. Its method on QUANTUM-SYSTEM passes its arguments on to #'D-THETA."))

;;;; Barenco B[3] Gate:

(defgeneric b[3] (quantum-system qubit[0] qubit[1] phi alpha theta)
  (:documentation "Barenco B[3] Singly-Universal Quantum Gate."))

(defgeneric barenco (quantum-system qubit[0] qubit[1] phi alpha theta)
  (:documentation "Alternate name for Quantum Operator #'B[3]. Its method on QUANTUM-SYSTEM passes its arguments on to #'B[3]."))

;;;; === [[ :: QUANTUM MEASUREMENT :: ]] ================================================================================================================== ;;;;

(defgeneric measure (quantum-system quantum-register)
  (:documentation "Bell Measurement quantum operation."))

(defgeneric m (quantum-system quantum-register)
  (:documentation "Bell Measurement Gate. Its method on QUANTUM-SYSTEM passes its arguments on to #'MEASURE."))

(defgeneric non-demolition-measurement (quantum-system quantum-register)
  (:documentation "Non-Demolition Measurement quantum operation."))

(defgeneric ndm (quantum-system quantum-register)
  (:documentation "Non-Demolition Measurement Gate. Its method on QUANTUM-SYSTEM passes its arguments on to #'NON-DEMOLITION-MEASUREMENT."))

;;;; === [[ :: ALTERNATE NAMES PASS ON TO THEIR MAIN GATES :: ]] =====================

;;; Each alternate name's method on QUANTUM-SYSTEM calls its main gate with
;;; the same arguments, so an implementation needs methods on the main names
;;; only.  A method an implementation defines on an alternate name for its
;;; own subclass of QUANTUM-SYSTEM is more specific, so it runs instead.

(defmethod unitary ((quantum-system quantum-system) qubit theta phi lamda)
  (u quantum-system qubit theta phi lamda))

(defmethod x ((quantum-system quantum-system) qubit)
  (pauli-x quantum-system qubit))

(defmethod quantum-not ((quantum-system quantum-system) qubit)
  (qnot quantum-system qubit))

(defmethod y ((quantum-system quantum-system) qubit)
  (pauli-y quantum-system qubit))

(defmethod z ((quantum-system quantum-system) qubit)
  (pauli-z quantum-system qubit))

(defmethod controlled-not ((quantum-system quantum-system) qubit[0] qubit[1])
  (cnot quantum-system qubit[0] qubit[1]))

(defmethod srn ((quantum-system quantum-system) qubit)
  (square-root-of-not quantum-system qubit))

(defmethod h ((quantum-system quantum-system) qubit)
  (hadamard quantum-system qubit))

(defmethod cphase ((quantum-system quantum-system) qubit[0] qubit[1] alpha)
  (controlled-phase quantum-system qubit[0] qubit[1] alpha))

(defmethod t-gate ((quantum-system quantum-system) qubit)
  (pi/8 quantum-system qubit))

(defmethod adjoint-pi/8 ((quantum-system quantum-system) qubit)
  (t-dagger quantum-system qubit))

(defmethod tdg ((quantum-system quantum-system) qubit)
  (t-dagger quantum-system qubit))

(defmethod s-gate ((quantum-system quantum-system) qubit)
  (pi/4 quantum-system qubit))

(defmethod s-dagger ((quantum-system quantum-system) qubit)
  (sdg quantum-system qubit))

(defmethod adjoint-pi/4 ((quantum-system quantum-system) qubit)
  (sdg quantum-system qubit))

(defmethod square-root-of-swap ((quantum-system quantum-system) qubit[0] qubit[1])
  (sqrt-swap quantum-system qubit[0] qubit[1]))

(defmethod cx ((quantum-system quantum-system) control target)
  (controlled-pauli-x quantum-system control target))

(defmethod cy ((quantum-system quantum-system) control target)
  (controlled-pauli-y quantum-system control target))

(defmethod cz ((quantum-system quantum-system) control target)
  (controlled-pauli-z quantum-system control target))

(defmethod ch ((quantum-system quantum-system) control target)
  (controlled-hadamard quantum-system control target))

(defmethod ccnot ((quantum-system quantum-system) qubit[0] qubit[1] qubit[2])
  (toffoli quantum-system qubit[0] qubit[1] qubit[2]))

(defmethod cswap ((quantum-system quantum-system) qubit[0] qubit[1] qubit[2])
  (fredkin quantum-system qubit[0] qubit[1] qubit[2]))

(defmethod deutsch ((quantum-system quantum-system) qubit[0] qubit[1] qubit[2] theta)
  (d-theta quantum-system qubit[0] qubit[1] qubit[2] theta))

(defmethod barenco ((quantum-system quantum-system) qubit[0] qubit[1] phi alpha theta)
  (b[3] quantum-system qubit[0] qubit[1] phi alpha theta))

(defmethod m ((quantum-system quantum-system) quantum-register)
  (measure quantum-system quantum-register))

(defmethod ndm ((quantum-system quantum-system) quantum-register)
  (non-demolition-measurement quantum-system quantum-register))
