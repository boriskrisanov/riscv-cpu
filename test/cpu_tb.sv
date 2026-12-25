module cpu_tb();

    control_signals_t control;

    logic[31:0] instruction;

    logic clk;
    logic[31:0] mem_read_result_1;
    logic[31:0] mem_read_result_2;
    logic reset;

    logic[31:0] mem_write_data;
    logic[31:0] mem_address_1;
    logic[31:0] mem_address_2;
    logic mem_write;

    cpu cpu (
        .clk(clk),
        .mem_read_result_1(mem_read_result_1),
        .mem_read_result_2(mem_read_result_2),
        .reset(reset),

        .mem_write_data(mem_write_data),
        .mem_address_1(mem_address_1),
        .mem_address_2(mem_address_2),
        .mem_write(mem_write)
    );

    task tick();
        #5 clk = 1;
        #5 clk = 0;
    endtask

    initial begin
        reset = 1;
        tick();
        reset = 0;
        tick();
    end

endmodule