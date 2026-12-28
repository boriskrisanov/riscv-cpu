typedef struct packed {
    ALU_FUNCTION alu_function;
    logic[31:0] alu_input_imm;
    logic alu_use_imm;
    logic alu_use_pc_as_a;
    logic[4:0] rf_write_addr;
    logic[4:0] rf_read_addr_a;
    logic[4:0] rf_read_addr_b;
    logic rf_read;
    logic rf_write;
    logic mem_write;
    logic mem_read;
    logic is_jump;
    logic is_branch;
    logic is_register_jump;
    logic[31:0] jump_offset;
} control_signals_t;

module cpu(
    input logic clk,
    input logic[31:0] mem_read_result_1,
    input logic[31:0] mem_read_result_2,
    input logic reset,

    output logic[31:0] mem_write_data,
    output logic[31:0] mem_address_1,
    output logic[31:0] mem_address_2,
    output logic mem_write
);

    control_signals_t control;

    logic[31:0] instruction;
    logic[31:0] pc;

    logic[31:0] rf_out_a;
    logic[31:0] rf_out_b;
    logic[31:0] alu_out;

    fetch fetch(
        .clk(clk),
        .reset(reset),
        .mem_data(mem_read_result_1),

        .is_jump(control.is_jump),
        .branch_taken(control.is_branch && alu_out == 1), // Decoder will set ALU to the correct compare function
        .is_register_jump(control.is_register_jump),
        .jump_offset(control.jump_offset),
        .rs1(rf_out_a),

        .mem_address(mem_address_1),
        .instruction(instruction),
        .pc_out(pc)
    );

    decoder decoder(
        .instruction(instruction),
        .control(control)
    );

    register_file rf(
        .clk(clk),
        .read_addr_a(control.rf_read_addr_a),
        .read_addr_b(control.rf_read_addr_b),
        .write_addr(control.rf_write_addr),
        .write_value(control.mem_read ? mem_read_result_2 : alu_out),
        .read_enable(control.rf_read),
        .write_enable(control.rf_write),

        .out_a(rf_out_a),
        .out_b(rf_out_b)
    );

    alu alu(
        .a(control.alu_use_pc_as_a ? pc : rf_out_a),
        .b(control.alu_use_imm ? control.alu_input_imm : rf_out_b),
        .func(control.alu_function),

        .out(alu_out)
    );

    // Only writes if control line is set
    assign mem_address_2 = alu_out;
    assign mem_write_data = rf_out_b;
    assign mem_write = control.mem_write && !reset;

endmodule