clc;
clear;
% Pre-fault voltage
Vf = 1.0;
% Sequence Impedance Input (Complex numbers used: R + jX)
Z1 = 0.05 + 1i*0.15; % Positive sequence impedance
Z2 = 0.05 + 1i*0.15; % Negative sequence impedance
Z0 = 0.02 + 1i*0.06; % Zero sequence impedance
% Fault Impedance (Short Circuit, 0 pu)
Z_fault = 0.0; % Fault Impedance
% Phase operator (a = 1 angle 120 deg)
a = exp(1i*(2*pi/3)); % Phase operator
fprintf('Select Fault Type:\n');
fprintf('1: Three-Phase Fault (LLL)\n');
fprintf('2: Single Line-to-Ground Fault (LG)\n');
fprintf('3: Line-to-Line Fault (LL)\n');
fprintf('4: Double Line-to-Ground Fault (LLG)\n');
fault_type = input('Enter your choice (1-4): ');

switch fault_type
    case 1 % Three-Phase Fault (LLL)
        fprintf('\n1: Three-Phase Fault (LLL) Analysis:\n');
        
        % LLL: Uses only the Z1 network.
        Z_eq = Z1 + Z_fault;
        I_LLL = Vf / Z_eq; 
        
        I_A = I_LLL;
        I_B = I_LLL * a^2;
        I_C = I_LLL * a;
        
        V_A = Z_fault * I_A; 
        V_B = Z_fault * I_B;
        V_C = Z_fault * I_C;
        Total_Fault_Current = abs(I_A);
        
    case 2 % Single Line-to-Ground Fault (LG)
        fprintf('\n2: Single Line-to-Ground Fault (LG) Analysis:\n');
        
        % LG: Z1, Z2, Z0 are connected in series (I1 = I2 = I0).
        Z_eq = Z1 + Z2 + Z0 + 3*Z_fault; 
        I1 = Vf / Z_eq;
        I2 = I1;
        I0 = I1;
        
        I_A = I0 + I1 + I2; 
        I_B = I0 + a^2*I1 + a*I2;
        I_C = I0 + a*I1 + a^2*I2;
        
        V1 = Vf - I1*Z1;
        V2 = 0 - I2*Z2;
        V0 = 0 - I0*Z0;
        
        V_A = V0 + V1 + V2;
        V_B = V0 + a^2*V1 + a*V2;
        V_C = V0 + a*V1 + a^2*V2;
        Total_Fault_Current = abs(I_A);
        
    case 3 % Line-to-Line Fault (LL)
        fprintf('\n3: Line-to-Line Fault (LL) Analysis:\n');
        
        % LL: Z1 and Z2 are connected in parallel (I1 = -I2). Z0 is zero.
        % Mathematically, this is represented by the sum Z1 + Z2.
        Z_eq = Z1 + Z2 + Z_fault; 
        I1 = Vf / Z_eq;
        I2 = -I1;
        I0 = 0;
        
        I_A = I0 + I1 + I2; % 0
        I_B = I0 + a^2*I1 + a*I2;
        I_C = I0 + a*I1 + a^2*I2;
        
        V1 = Vf - I1*Z1;
        V2 = 0 - I2*Z2;
        V0 = 0;
        
        V_A = V0 + V1 + V2; 
        V_B = V0 + a^2*V1 + a*V2; 
        V_C = V0 + a*V1 + a^2*V2;
        Total_Fault_Current = abs(I_B);
        
    case 4 % Double Line-to-Ground Fault (LLG)
        fprintf('\n4: Double Line-to-Ground Fault (LLG) Analysis:\n');
        
        % LLG: Z2+Zf and Z0+3Zf are in parallel, which is in series with Z1.
        Z_a = Z2 + Z_fault;
        Z_b = Z0 + 3*Z_fault;
        % Calculate parallel impedance
        Z_p = (Z_a * Z_b) / (Z_a + Z_b);
        Z_eq = Z1 + Z_p;
        
        I1 = Vf / Z_eq;
        % Calculate I2 and I0 using Current Divider Rule (KCL)
        I2 = -I1 * Z_b / (Z_a + Z_b);
        I0 = -I1 * Z_a / (Z_a + Z_b);
        
        I_A = I0 + I1 + I2; % 0
        I_B = I0 + a^2*I1 + a*I2;
        I_C = I0 + a*I1 + a^2*I2;
        
        V1 = Vf - I1*Z1;
        V2 = 0 - I2*Z2;
        V0 = 0 - I0*Z0;
        V_A = V0 + V1 + V2; 
        V_B = V0 + a^2*V1 + a*V2; 
        V_C = V0 + a*V1 + a^2*V2;
        Total_Fault_Current = abs(3*I0); % Ground Current (Ig = 3*I0)
        
    otherwise
        error('Invalid fault type selected.');
end

%display Results
fprintf('\n--- Results at the Fault Point (Per Unit) ---\n');
V_f = [V_A; V_B; V_C];
fprintf('Faulted Voltages (V_A, V_B, V_C):\n');
disp(V_f);
I_f = [I_A; I_B; I_C];
fprintf('Faulted Currents (I_A, I_B, I_C):\n');
disp(I_f);
fprintf('Total Fault Current Magnitude: %.3f pu\n', Total_Fault_Current);
fprintf('\nResult in Matrix Form [Voltage | Current]:\n');
result_matrix = [V_f, I_f];
disp(result_matrix);