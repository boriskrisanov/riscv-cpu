module decoder_tb();

logic[31:0] instruction;
ALU_FUNCTION alu_function;
logic[4:0] rf_reg_in;
logic[4:0] rf_reg_out;
logic[31:0] alu_input_imm;

decoder decoder (
    .instruction(instruction),
    .alu_function(alu_function),
    .rf_reg_in(rf_reg_in),
    .rf_reg_out(rf_reg_out),
    .alu_input_imm(alu_input_imm)
);

initial begin

    instruction = 32'b000000000000_10101_000_01010_0010011;
    #1;
    assert(alu_function == ADD);
    assert(rf_reg_in == 5'b01010);
    assert(rf_reg_out == 5'b10101);

end

endmodule