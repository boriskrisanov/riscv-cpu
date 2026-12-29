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
    logic[31:25] funct7;
    logic[19:15] rs1;
    logic[24:20] rs2;
    logic[31:20] i_immediate;
    logic[31:25] s_offset_high;
    logic[11:7] s_offset_low;
    logic[20:1] j_immediate;
    logic[12:1] b_offset;

    logic[31:0] i_immediate_sign_extended;
    logic[31:0] s_offset_sign_extended;
    logic[31:0] j_immediate_sign_extended;
    logic[31:0] b_offset_sign_extended;


    assign instr_opcode = instruction[6:0];
    assign rd = instruction[11:7];
    assign funct3 = instruction[14:12];
    assign funct7 = instruction[31:25];
    assign rs1 = instruction[19:15];
    assign rs2 = instruction[24:20];
    assign i_immediate = instruction[31:20];
    assign s_offset_high = instruction[31:25];
    assign s_offset_low = instruction[11:7];

    assign i_immediate_sign_extended = i_immediate[31] == 0 ? {20'b0, i_immediate} : {20'b1, i_immediate};
    assign s_offset_sign_extended = s_offset_high[31] == 0 ? {20'b0, s_offset_high, s_offset_low} : {20'b1, s_offset_high, s_offset_low};

    assign j_immediate = {instruction[31], instruction[19:12], instruction[20], instruction[30:21]};
    assign j_immediate_sign_extended = j_immediate[20] == 0 ? {12'b0, j_immediate} : {12'b1, j_immediate};

    assign b_offset = {instruction[31], instruction[7], instruction[30:25], instruction[11:8]};
    assign b_offset_sign_extended = b_offset[12] == 0 ? {20'b0, b_offset} : {20'b1, b_offset};

    OPCODE final_opcode;

    always_comb begin
        final_opcode = OP_ADDI;
        case (instr_opcode)
            7'b0110111: final_opcode = OP_LUI;
            7'b0010111: final_opcode = OP_AUIPC;
            7'b1101111: final_opcode = OP_JAL; 
            7'b1100111: final_opcode = OP_JALR;
            7'b1100011: begin
                case (funct3)
                    3'b000: final_opcode = OP_BEQ;
                    3'b001: final_opcode = OP_BNE;
                    3'b100: final_opcode = OP_BLT;
                    3'b110: final_opcode = OP_BGE;
                    3'b111: final_opcode = OP_BGEU;
                    default: ;
                endcase
            end
            7'b0000011: begin
                case (funct3)
                    3'b000: final_opcode = OP_LB;
                    3'b001: final_opcode = OP_LH;
                    3'b010: final_opcode = OP_LW;
                    3'b100: final_opcode = OP_LBU;
                    3'b101: final_opcode = OP_LHU;
                    default: ;
                endcase
            end
            7'b0100011: begin
                case (funct3)
                    3'b000: final_opcode = OP_SB;
                    3'b001: final_opcode = OP_SH;
                    3'b010: final_opcode = OP_SW;
                    default: ;
                endcase
            end
            7'b0010011: begin
                case (funct3)
                    3'b000: final_opcode = OP_ADDI;
                    3'b010: final_opcode = OP_SLTI;
                    3'b011: final_opcode = OP_SLTIU;
                    3'b100: final_opcode = OP_XORI;
                    3'b110: final_opcode = OP_ORI;
                    3'b111: final_opcode = OP_ANDI;
                    3'b001: final_opcode = OP_SLLI;
                    3'b101: begin
                        if (funct7 == 7'b0000000) final_opcode = OP_SRLI;
                        else if (funct7 == 7'b0100000) final_opcode = OP_SRAI;
                    end
                endcase
            end
            7'b0110011: begin
                case (funct3)
                    3'b000: begin
                        if (funct7 == 7'b0000000) final_opcode = OP_ADD;
                        else if (funct7 == 7'b0100000) final_opcode = OP_SUB;
                    end
                    3'b001: final_opcode = OP_SLL;
                    3'b010: final_opcode = OP_SLT;
                    3'b011: final_opcode = OP_SLTU;
                    3'b100: final_opcode = OP_XOR;
                    3'b101: begin
                        if (funct7 == 7'b0000000) final_opcode = OP_SRL;
                        else if (funct7 == 7'b0100000) final_opcode = OP_SRA;
                    end
                    3'b110: final_opcode = OP_OR;
                    3'b111: final_opcode = OP_AND;
                endcase
            end
            default: ;
            // TODO rest
        endcase
    end

    always_comb begin
        // nop/passthrough
        control.alu_function = ADD;
        control.alu_input_imm = 0;
        control.alu_use_imm = 0;
        control.alu_use_pc_as_a = 0;

        // Both zero
        control.rf_read_addr_a = 0;
        control.rf_read_addr_b = 0;
        control.rf_read = 1;
        control.rf_write = 0;
        
        control.is_jump = 0;
        control.is_branch = 0;
        control.jump_offset = 0;
        control.is_register_jump = 0;

        control.load_store_size = 0;
        control.load_store_is_signed = 0;
        control.load_store_read_not_write = 0;
        control.is_load_store = 0;

        control.rf_write_addr = rd; // Write is disabled by default anyway, but rd will already be set

        case (final_opcode)
            // Unconditional jumps
            // https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html#1-1-5-1-unconditional-jumps

            OP_JAL: begin
                // Store current pc + 4 (next instruction addr) in rd
                control.alu_function = ADD;
                control.alu_input_imm = 32'd4;
                control.alu_use_imm = 1;
                control.alu_use_pc_as_a = 1;
                control.rf_write = 1;
                // pc' =  pc + (offset << 1) handled by fetch unit
                control.is_jump = 1;
                control.jump_offset = j_immediate_sign_extended;
            end
            OP_JALR: begin
                // Store current pc + 4 (next instruction addr) in rd
                control.alu_function = ADD;
                control.alu_input_imm = 32'd4;
                control.alu_use_imm = 1;
                control.alu_use_pc_as_a = 1;
                control.rf_write = 1;

                // Fetch unit needs rs1 to compute jump address
                control.rf_read_addr_a = rs1;

                control.is_jump = 1;
                control.is_register_jump = 1;
                control.jump_offset = i_immediate_sign_extended;
            end

            // Conditional branches
            // https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html#1-1-5-2-conditional-branches

            // TODO Clean up code
            OP_BEQ, OP_BNE: begin 
                control.rf_read_addr_a = rs1;
                control.rf_read_addr_b = rs2;
                control.is_branch = 1;
                control.jump_offset = b_offset_sign_extended;

                case (final_opcode)
                    OP_BEQ: control.alu_function = COMPARE_EQ;
                    OP_BNE: control.alu_function = COMPARE_NE;
                    OP_BLT: control.alu_function = COMPARE_LT;
                    OP_BLTU: control.alu_function = COMPARE_LTU;
                    OP_BGE: control.alu_function = COMPARE_GE;
                    OP_BGEU: control.alu_function = COMPARE_GEU;
                endcase 
            end

            // Register-immediate

            OP_ADDI: begin
                control.alu_function = ADD;
                control.alu_input_imm = i_immediate_sign_extended;
                control.alu_use_imm = 1;
                control.rf_read_addr_a = rs1;
                control.rf_write = 1;
            end
            OP_SLTI: begin
                control.alu_function = SLT;
                control.alu_input_imm = i_immediate_sign_extended;
                control.alu_use_imm = 1;
                control.rf_read_addr_a = rs1;
                control.rf_write = 1;
            end
            OP_XORI: begin
                control.alu_function = XOR;
                control.alu_input_imm = i_immediate_sign_extended;
                control.alu_use_imm = 1;
                control.rf_read_addr_a = rs1;
                control.rf_write = 1;
            end
            OP_ORI: begin
                control.alu_function = OR;
                control.alu_input_imm = i_immediate_sign_extended;
                control.alu_use_imm = 1;
                control.rf_read_addr_a = rs1;
                control.rf_write = 1;
            end
            OP_ANDI: begin
                control.alu_function = AND;
                control.alu_input_imm = i_immediate_sign_extended;
                control.alu_use_imm = 1;
                control.rf_read_addr_a = rs1;
                control.rf_write = 1;
            end
            OP_SLLI: begin
                control.alu_function = SLL;
                control.alu_input_imm = i_immediate_sign_extended;
                control.alu_use_imm = 1;
                control.rf_read_addr_a = rs1;
                control.rf_write = 1;
            end
            OP_SRLI: begin
                control.alu_function = SRL;
                control.alu_input_imm = i_immediate_sign_extended;
                control.alu_use_imm = 1;
                control.rf_read_addr_a = rs1;
                control.rf_write = 1;
            end
            OP_SRAI: begin
                control.alu_function = SRA;
                control.alu_input_imm = i_immediate_sign_extended;
                control.alu_use_imm = 1;
                control.rf_read_addr_a = rs1;
                control.rf_write = 1;
            end


            // Register-register

            OP_ADD: begin 
                control.alu_function = ADD;
                control.alu_use_imm = 0;
                control.rf_read_addr_a = rs1;
                control.rf_read_addr_b = rs2;
                control.rf_write = 1;
            end
            OP_SUB: begin 
                control.alu_function = SUB;
                control.alu_use_imm = 0;
                control.rf_read_addr_a = rs1;
                control.rf_read_addr_b = rs2;
                control.rf_write = 1;
            end
            OP_SLL: begin 
                control.alu_function = SLL;
                control.alu_use_imm = 0;
                control.rf_read_addr_a = rs1;
                control.rf_read_addr_b = rs2;
                control.rf_write = 1;
            end
            OP_SLT: begin 
                control.alu_function = SLT;
                control.alu_use_imm = 0;
                control.rf_read_addr_a = rs1;
                control.rf_read_addr_b = rs2;
                control.rf_write = 1;
            end
            OP_SLTU: begin 
                
            end
            OP_XOR: begin 
                control.alu_function = XOR;
                control.alu_use_imm = 0;
                control.rf_read_addr_a = rs1;
                control.rf_read_addr_b = rs2;
                control.rf_write = 1;
            end
            OP_SRL: begin 
                control.alu_function = SRL;
                control.alu_use_imm = 0;
                control.rf_read_addr_a = rs1;
                control.rf_read_addr_b = rs2;
                control.rf_write = 1;
            end
            OP_SRA: begin 
                control.alu_function = SRA;
                control.alu_use_imm = 0;
                control.rf_read_addr_a = rs1;
                control.rf_read_addr_b = rs2;
                control.rf_write = 1;
            end
            OP_OR: begin 
                control.alu_function = OR;
                control.alu_use_imm = 0;
                control.rf_read_addr_a = rs1;
                control.rf_read_addr_b = rs2;
                control.rf_write = 1;
            end
            OP_AND: begin 
                control.alu_function = AND;
                control.alu_use_imm = 0;
                control.rf_read_addr_a = rs1;
                control.rf_read_addr_b = rs2;
                control.rf_write = 1;
            end

            // Load/store

            OP_SW, OP_SH, OP_SB: begin
                // address = rs1 + offset
                control.alu_function = ADD;
                control.alu_input_imm = s_offset_sign_extended;
                control.alu_use_imm = 1;
                control.rf_read_addr_a = rs1;
                control.rf_read_addr_b = rs2;
                control.is_load_store = 1;
                control.load_store_read_not_write = 0;
                control.load_store_is_signed = 1;
                case (final_opcode)
                    OP_SW: control.load_store_size = 2; 
                    OP_SH: control.load_store_size = 1; 
                    OP_SB: control.load_store_size = 0; 
                endcase
            end
            OP_LB, OP_LH, OP_LW, OP_LBU, OP_LHU: begin
                // address = rs1 + offset
                control.alu_function = ADD;
                control.alu_input_imm = i_immediate_sign_extended;
                control.alu_use_imm = 1;
                control.rf_read_addr_a = rs1;

                control.is_load_store = 1;
                control.load_store_read_not_write = 1;
                control.load_store_is_signed = !(final_opcode == OP_LBU || final_opcode == OP_LHU);
                case (final_opcode)
                    OP_LW: control.load_store_size = 2; 
                    OP_LH, OP_LHU: control.load_store_size = 1; 
                    OP_LB, OP_LBU: control.load_store_size = 0; 
                endcase

                control.rf_write = 1;
            end
            
            default: begin
                
             end
        endcase
    end

endmodule

