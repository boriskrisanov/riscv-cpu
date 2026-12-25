typedef struct packed {
    ALU_FUNCTION alu_function;
    logic[31:0] alu_input_imm;
    logic[4:0] rf_reg_in;
    logic[4:0] rf_reg_out;
} control_signals_t;

module cpu(
    input logic clk
);

control_signals_t control;

decoder decoder(
    
);

alu alu(
    
);

endmodule