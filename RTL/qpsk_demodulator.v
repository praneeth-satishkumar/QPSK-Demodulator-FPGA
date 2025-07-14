`timescale 1ns / 1ps
module qpsk_demodulator(
    input clk,
    input reset,
    input sample_valid,
    input [7:0] sample_in,
    output reg [1:0] bit_out,
    output reg bit_valid
);

    // FSM state encoding
    localparam IDLE           = 3'b000,
               SAMPLE         = 3'b001,
               INPUT_REG_STAGE= 3'b010,
               MUL_STAGE      = 3'b011,
               ACCUM_STAGE    = 3'b100,
               OUTPUT         = 3'b101;

    parameter SAMPLE_COUNT = 10;

    // State
    reg [2:0] state = IDLE;

    // Data arrays
    reg signed [7:0] I_component [0:SAMPLE_COUNT-1];
    reg signed [7:0] Q_component [0:SAMPLE_COUNT-1];
    reg signed [7:0] cosLUT [0:SAMPLE_COUNT-1];
    reg signed [7:0] sinLUT [0:SAMPLE_COUNT-1];

    // Indices and flags
    reg [3:0] i_index;
    reg [3:0] q_index;
    reg [3:0] process_index;
    reg is_I_sample;

    // DSP Inputs
    reg signed [7:0] i_sample_dsp_in;
    reg signed [7:0] q_sample_dsp_in;
    reg signed [7:0] cos_dsp_in;
    reg signed [7:0] sin_dsp_in;

    // DSP Multiplier Outputs
    reg signed [15:0] mul_I_dsp_out;
    reg signed [15:0] mul_Q_dsp_out;

    // Accumulator Registers
    (* use_dsp = "yes" *) reg signed [15:0] sum_I_accum_reg;
    (* use_dsp = "yes" *) reg signed [15:0] sum_Q_accum_reg;

    reg signed [15:0] sum_I_feedback;
    reg signed [15:0] sum_Q_feedback;

    // LUT values
    initial begin
        cosLUT[0] = 127;  cosLUT[1] = 104;  cosLUT[2] = 40;
        cosLUT[3] = -40;  cosLUT[4] = -104; cosLUT[5] = -128;
        cosLUT[6] = -104; cosLUT[7] = -40;  cosLUT[8] = 40;
        cosLUT[9] = 104;

        sinLUT[0] = 0;    sinLUT[1] = 75;   sinLUT[2] = 122;
        sinLUT[3] = 122;  sinLUT[4] = 75;   sinLUT[5] = 0;
        sinLUT[6] = -75;  sinLUT[7] = -122; sinLUT[8] = -122;
        sinLUT[9] = -75;
    end

    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            i_index <= 0;
            q_index <= 0;
            process_index <= 0;
            bit_out <= 0;
            bit_valid <= 0;
            sum_I_feedback <= 0;
            sum_Q_feedback <= 0;
            i_sample_dsp_in <= 0;
            q_sample_dsp_in <= 0;
            cos_dsp_in <= 0;
            sin_dsp_in <= 0;
            mul_I_dsp_out <= 0;
            mul_Q_dsp_out <= 0;
            sum_I_accum_reg <= 0;
            sum_Q_accum_reg <= 0;
            is_I_sample <= 1;
        end else begin
            bit_valid <= 0;

            case (state)
                IDLE: begin
                    if (sample_valid && sample_in == 8'd255) begin
                        i_index <= 0;
                        q_index <= 0;
                        is_I_sample <= 1;
                        sum_I_feedback <= 0;
                        sum_Q_feedback <= 0;
                        state <= SAMPLE;
                    end
                end

                SAMPLE: begin
                    if (sample_valid && sample_in != 8'd255) begin
                        if (is_I_sample && i_index < SAMPLE_COUNT) begin
                            I_component[i_index] <= sample_in - 128;
                            i_index <= i_index + 1;
                        end else if (q_index < SAMPLE_COUNT) begin
                            Q_component[q_index] <= sample_in - 128;
                            q_index <= q_index + 1;
                        end
                        is_I_sample <= ~is_I_sample;
                    end

                    if (q_index == SAMPLE_COUNT) begin
                        process_index <= 0;
                        state <= INPUT_REG_STAGE;
                    end
                end

                INPUT_REG_STAGE: begin
                    i_sample_dsp_in <= I_component[process_index];
                    q_sample_dsp_in <= Q_component[process_index];
                    cos_dsp_in      <= cosLUT[process_index];
                    sin_dsp_in      <= sinLUT[process_index];
                    state <= MUL_STAGE;
                end

                MUL_STAGE: begin
                    mul_I_dsp_out <= i_sample_dsp_in * cos_dsp_in;
                    mul_Q_dsp_out <= q_sample_dsp_in * sin_dsp_in;
                    state <= ACCUM_STAGE;
                end

                ACCUM_STAGE: begin
                    sum_I_feedback <= sum_I_feedback + mul_I_dsp_out;
                    sum_Q_feedback <= sum_Q_feedback + mul_Q_dsp_out;
                    sum_I_accum_reg <= sum_I_feedback;
                    sum_Q_accum_reg <= sum_Q_feedback;

                    if (process_index == SAMPLE_COUNT - 1) begin
                        state <= OUTPUT;
                    end else begin
                        process_index <= process_index + 1;
                        state <= INPUT_REG_STAGE;
                    end
                end

                OUTPUT: begin
                    if (sum_I_accum_reg < 0)
                        bit_out <= (sum_Q_accum_reg < 0) ? 2'b00 : 2'b01;
                    else
                        bit_out <= (sum_Q_accum_reg < 0) ? 2'b10 : 2'b11;

                    bit_valid <= 1;

                    // Prep for next symbol (wait for next sync byte)
                    state <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
