module decoder(
    input logic[31:0] instruction,

    output ALU_FUNCTION alu_function
);

    // https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html#1-1-4-1-integer-register-immediate-instructions
    // https://docs.riscv.org/reference/isa/v20260120/unpriv/rv-32-64g.html

    logic[5:0] opcode;
    logic[11:7] rd;
    logic[14:12] funct3;
    logic[19:15] rs1;
    logic[31:20] i_immediate;

    assign opcode = instruction[5:0];
    assign rd = instruction[11:7];
    assign funct3 = instruction[14:12];
    assign rs1 = instruction[19:15];
    assign i_immediate = instruction[31:20];

    // Lower two bits are always 11
    always_comb begin
        alu_function = NOP;

        case (opcode)
            5'b0010011: begin
                case (funct3)
                    3'b000: alu_function = ADD;
                    default: ;
                endcase

            end

            default: ;
        endcase
    end

endmodule

