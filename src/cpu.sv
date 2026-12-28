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
    logic is_jump;
    logic is_branch;
    logic is_register_jump;
    logic[31:0] jump_offset;
    logic is_load_store;
    logic[1:0] load_store_size;
    logic load_store_is_signed;
    logic load_store_read_not_write;
} control_signals_t;

module cpu(
    input logic clk,
    input logic[31:0] mem_read_result_1,
    input logic[31:0] mem_read_result_2,
    input logic reset,

    output logic[31:0] mem_write_data,
    output logic[3:0] mem_write_byte_enable,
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
    logic[31:0] load_store_out;

    load_store load_store(
        .mem_data_in(mem_read_result_2),
        .addr(alu_out),
        .size(control.load_store_size),
        .is_signed(control.load_store_is_signed),
        .read_not_write(control.load_store_read_not_write), // 1 = read, 0 = write
        .enable(control.is_load_store),
        .write_value(rf_out_b),

        .mem_addr_out(mem_address_2),
        .mem_data_out(mem_write_data),
        .mem_byte_write_enable(mem_write_byte_enable),
        .result(load_store_out)
    );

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
        .write_value(control.is_load_store ? load_store_out : alu_out),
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
    // assign mem_address_2 = alu_out;
    // assign mem_write_data = rf_out_b;
    assign mem_write = control.is_load_store && !reset;

endmodule