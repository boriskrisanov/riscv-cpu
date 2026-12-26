// Note: not RV opcode field
typedef enum {
    OP_LUI,
    OP_AUIPC,
    OP_JAL,
    OP_JALR,
    OP_BEQ,
    OP_BNE,
    OP_BLT,
    OP_BGE,
    OP_BLTU,
    OP_BGEU,
    OP_LB,
    OP_LH,
    OP_LW,
    OP_LBU,
    OP_LHU,
    OP_SB,
    OP_SH,
    OP_SW,
    OP_ADDI,
    OP_SLTI,
    OP_SLTIU,
    OP_XORI,
    OP_ORI,
    OP_ANDI,
    OP_SLLI,
    OP_SRLI,
    OP_SRAI,
    OP_ADD,
    OP_SUB,
    OP_SLL,
    OP_SLT,
    OP_SLTU,
    OP_XOR,
    OP_SRL,
    OP_SRA,
    OP_OR,
    OP_AND,
    OP_FENCE,
    OP_FENCE_TSO,
    OP_PAUSE,
    OP_ECALL,
    OP_EBREAK
} OPCODE;

module decoder(
    input logic[31:0] instruction,

    output control_signals_t control
);

    // https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html#1-1-4-1-integer-register-immediate-instructions
    // https://docs.riscv.org/reference/isa/v20260120/unpriv/rv-32-64g.html

    logic[6:0] instr_opcode;
    logic[11:7] rd;
    logic[14:12] funct3;
    logic[19:15] rs1;
    logic[24:20] rs2;
    logic[31:20] i_immediate;
    logic[31:25] s_offset_high;
    logic[11:7] s_offset_low;

    logic[31:0] i_immediate_sign_extended;
    logic[31:0] s_offset_sign_extended;

    assign instr_opcode = instruction[6:0];
    assign rd = instruction[11:7];
    assign funct3 = instruction[14:12];
    assign rs1 = instruction[19:15];
    assign rs2 = instruction[24:20];
    assign i_immediate = instruction[31:20];
    assign s_offset_high = instruction[31:25];
    assign s_offset_low = instruction[11:7];

    assign i_immediate_sign_extended = i_immediate[31] == 0 ? {20'b0, i_immediate} : {20'b1, i_immediate};
    assign s_offset_sign_extended = s_offset_high[31] == 0 ? {20'b0, s_offset_high, s_offset_low} : {20'b1, s_offset_high, s_offset_low};

    assign control.rf_write_addr = rd;

    OPCODE final_opcode;

    always_comb begin
        final_opcode = OP_ADDI;

        if (instr_opcode == 7'b0010011) begin
            if (funct3 == 3'b000) final_opcode = OP_ADDI;
            else if (funct3 == 3'b010) final_opcode = OP_SLTI;
            else if (funct3 == 3'b100) final_opcode = OP_XORI;
            else if (funct3 == 3'b110) final_opcode = OP_ORI;
            else if (funct3 == 3'b111) final_opcode = OP_ANDI;
        end
        else if (instr_opcode == 7'b0100011) begin
            if (funct3 == 3'b010) final_opcode = OP_SW;
        end
        else if (instr_opcode == 7'b0000011) begin
            if (funct3 == 3'b010) final_opcode = OP_LW;
        end
    end

    always_comb begin
        control.rf_read_addr_a = 0;
        // Default: nop/passthrough
        control.alu_function = ADD;
        control.alu_input_imm = 0;
        control.alu_use_imm = 1;
        control.rf_read = 1;
        control.rf_write = 1;
        control.rf_read_addr_b = 0;

        case (final_opcode)
            OP_ADDI: begin
                control.alu_function = ADD;
                control.alu_input_imm = i_immediate_sign_extended;
                control.rf_read_addr_a = rs1;
            end
            OP_SLTI: begin
                control.alu_function = SLT;
                control.alu_input_imm = i_immediate_sign_extended;
                control.rf_read_addr_a = rs1;
             end
            OP_XORI: begin
                control.alu_function = XOR;
                control.alu_input_imm = i_immediate_sign_extended;
                control.rf_read_addr_a = rs1;
             end
            OP_ORI: begin
                control.alu_function = OR;
                control.alu_input_imm = i_immediate_sign_extended;
                control.rf_read_addr_a = rs1;
             end
            OP_ANDI: begin
                control.alu_function = AND;
                control.alu_input_imm = i_immediate_sign_extended;
                control.rf_read_addr_a = rs1;
             end
            OP_SW: begin
                // address = rs1 + offset
                control.alu_function = ADD;
                control.alu_input_imm = s_offset_sign_extended;
                control.rf_read_addr_a = rs1;
                control.rf_read_addr_b = rs2;
                control.mem_write = 1;
             end
            OP_LW: begin
                // address = rs1 + offset
                control.alu_function = ADD;
                control.alu_input_imm = i_immediate_sign_extended;
                control.rf_read_addr_a = rs1;
                control.mem_read = 1;
                control.rf_write = 1; // TODO: Can be replaced with zero register
                control.rf_write_addr = rd;
            end
            default: begin end
        endcase
    end

endmodule

