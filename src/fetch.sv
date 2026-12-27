module fetch(
    input logic clk,
    input logic reset,
    input logic[31:0] mem_data, // Memory read result

    // Provided by decoder, offset is sign extended
    input logic is_jump,
    input logic is_register_jump,
    input logic[31:0] jump_offset,
    input logic[31:0] rs1,

    output logic[31:0] mem_address, // Requested read address
    output logic[31:0] instruction,
    output logic[31:0] pc_out
);
    // NOTE: See https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html#1-1-5-control-transfer-instructions

    logic[31:0] pc;

    always_ff @(posedge clk) begin
        // Set next address
        if (reset) pc <= 0;
        else if (is_jump) begin 
            if (is_register_jump) pc <= pc + ((jump_offset + rs1) & 32'hFFFFFFFE);
            // offset is multiple of 2 bytes
            else pc <= pc + (jump_offset << 32'd1); // TODO: Can be done without shifting by reodering bits in decoder
        end
        else pc <= pc + 'd4;
    end

    // Immediately output next instruction
    assign mem_address = pc;
    assign pc_out = pc;
    assign instruction = mem_data;
endmodule