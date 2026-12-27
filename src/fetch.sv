module fetch(
    input logic clk,
    input logic reset,
    input logic[31:0] mem_data, // Memory read result

    // Provided by decoder, offset is sign extended
    input logic is_jump,
    input logic[31:0] jump_offset,

    output logic[31:0] mem_address, // Requested read address
    output logic[31:0] instruction,
    output logic[31:0] pc_out
);
    // NOTE: See https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html#1-1-5-control-transfer-instructions

    logic[31:0] pc;

    always_ff @(posedge clk) begin
        // Set next address
        if (reset) pc <= 0;
        // offset is multiple of 2 bytes
        else if (is_jump) pc <= pc + (jump_offset << 32'd1); // TODO: Can be done without shifting by reodering bits in decoder
        else pc <= pc + 'd4;
    end

    // Immediately output next instruction
    assign mem_address = pc;
    assign pc_out = pc;
    assign instruction = mem_data;
endmodule