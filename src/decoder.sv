module decoder(
    input logic[31:0] instruction,

    output control_signals_t control
    // output ALU_FUNCTION alu_function,
    // output logic[31:0] alu_input_imm,
    // output logic alu_use_imm,
    // output logic[4:0] rf_reg_in,
    // output logic[4:0] rf_reg_out
);

    // https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html#1-1-4-1-integer-register-immediate-instructions
    // https://docs.riscv.org/reference/isa/v20260120/unpriv/rv-32-64g.html

    logic[6:0] opcode;
    logic[11:7] rd;
    logic[14:12] funct3;
    logic[19:15] rs1;
    logic[31:20] i_immediate;

    logic[31:0] i_immediate_sign_extended;

    assign opcode = instruction[6:0];
    assign rd = instruction[11:7];
    assign funct3 = instruction[14:12];
    assign rs1 = instruction[19:15];
    assign i_immediate = instruction[31:20];

    assign i_immediate_sign_extended = i_immediate[31] == 0 ? {20'b0, i_immediate} : {20'b1, i_immediate};

    assign control.rf_write_addr = rd;

    // Lower two bits are always 11
    always_comb begin
        control.rf_read_addr_a = 0;
        // Default: nop/passthrough
        control.alu_function = ADD;
        control.alu_input_imm = 0;
        control.alu_use_imm = 1;
        control.rf_read = 1;
        control.rf_write = 1;
        control.rf_read_addr_b = 0;

        case (opcode)
            7'b0010011: begin
                case (funct3)
                    3'b000: begin
                        // ADDI
                        control.alu_function = ADD;
                        control.alu_input_imm = i_immediate_sign_extended;
                        control.rf_read_addr_a = rs1;
                    end
                    3'b010: begin
                        // SLTI
                        control.alu_function = SLT;
                        control.alu_input_imm = i_immediate_sign_extended;
                        control.rf_read_addr_a = rs1;
                    end
                    3'b100: begin
                        // XORI
                        control.alu_function = XOR;
                        control.alu_input_imm = i_immediate_sign_extended;
                        control.rf_read_addr_a = rs1;
                    end
                    3'b110: begin
                        // ORI
                        control.alu_function = OR;
                        control.alu_input_imm = i_immediate_sign_extended;
                        control.rf_read_addr_a = rs1;
                    end
                    3'b111: begin
                        // ANDI
                        control.alu_function = AND;
                        control.alu_input_imm = i_immediate_sign_extended;
                        control.rf_read_addr_a = rs1;
                    end
                    default: ;
                endcase

            end

            default: ;
        endcase
    end

endmodule

