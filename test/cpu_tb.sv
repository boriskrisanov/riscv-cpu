module cpu_tb();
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

        // andi x1, x1, 0 
        mem_read_result_1 = 32'b 000000000000_00001_111_00001_0010011;
        tick();
        assert(cpu.rf.registers[1] == 0);

        // addi x1, x1, 1
        mem_read_result_1 = 32'b 000000000001_00001_000_00001_0010011;
        tick();
        
        assert(cpu.control.alu_function == ADD);
        assert(cpu.control.rf_read_addr_a == 1);
        assert(cpu.control.rf_write_addr == 1);

        tick();
        assert(cpu.rf.registers[1] == 1);
    end

endmodule