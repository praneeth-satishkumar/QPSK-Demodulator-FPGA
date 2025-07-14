clc;
clear;
close all;
sp = serialport("COM13", 9600);

% Original binary data to transmit
input_bits = [0 1 0 0 1 1];

% Visualize original binary data
figure(1)
stem(input_bits, 'filled', 'LineWidth', 2);
grid on;
title('Original Bit Stream');
xlabel('Bit Index');
ylabel('Bit Value');
axis([0 11 -0.2 1.2]);

% NRZ Mapping: 0 -> -1, 1 -> +1
nrz_bits = 2 * input_bits - 1;

% Serial to Parallel Conversion: 2 rows for I & Q channels
sp_stream = reshape(nrz_bits, 2, []);

% Define timing parameters
bitrate = 1e6;
fc = bitrate;           % Carrier frequency
Tb = 1 / bitrate;       % Bit period
t = Tb/10 : Tb/10 : Tb; % Time vector for one bit

% QPSK Modulation
I_component = [];
Q_component = [];
modulated_signal = [];

for idx = 1:length(input_bits)/2
    I_wave = sp_stream(1, idx) * cos(2*pi*fc*t);
    Q_wave = sp_stream(2, idx) * sin(2*pi*fc*t);

    I_component = [I_component, I_wave];
    Q_component = [Q_component, Q_wave];
    
    modulated_signal = [modulated_signal, I_wave + Q_wave];
end

Tx_sig = modulated_signal;
q = fixed.Quantizer('Signed', true, ...
                    'WordLength', 8, ...
                    'FractionLength', 0, ...
                    'RoundingMethod', 'Round', ...
                    'OverflowAction', 'Saturate');
I_rx = quantize(q, I_component);
Q_rx = quantize(q, Q_component);
I_rx = uint8(I_rx + 128);
Q_rx = uint8(Q_rx + 128);


numSymbols = length(I_rx);
sync_byte = uint8(255);
packet = zeros(1, numSymbols * 3, 'uint8');

packet(1:3:end) = sync_byte;
packet(2:3:end) = I_rx;
packet(3:3:end) = Q_rx;

disp(packet);


% Write to UART
write(sp, packet, 'uint8');

total_time = Tb/10 : Tb/10 : (Tb * length(input_bits)) / 2;

% Plot Modulated Signal
figure(2)
subplot(3,1,1);
plot(total_time, I_component, 'LineWidth', 2); grid on;
title('In-Phase Component of QPSK');
xlabel('Time (s)');
ylabel('Amplitude (V)');

subplot(3,1,2);
plot(total_time, Q_component, 'LineWidth', 2); grid on;
title('Quadrature Component of QPSK');
xlabel('Time (s)');
ylabel('Amplitude (V)');

subplot(3,1,3);
plot(total_time, modulated_signal, 'r', 'LineWidth', 2); grid on;
title('QPSK Modulated Signal');
xlabel('Time (s)');
ylabel('Amplitude (V)');
