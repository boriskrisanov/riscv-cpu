module cpu_tb();
    logic clk;
    logic[31:0] mem_read_result_1;
    logic[31:0] mem_read_result_2;
    logic reset;

    logic[31:0] mem_write_data;
    logic[31:0] mem_address_1;
    logic[31:0] mem_address_2;
    logic mem_write;
    logic[3:0] mem_write_byte_enable;

    logic[31:0] mem[0:128*32 - 1];

    cpu cpu (
        .clk(clk),
        .mem_read_result_1(mem_read_result_1),
        .mem_read_result_2(mem_read_result_2),
        .reset(reset),

        .mem_write_data(mem_write_data),
        .mem_write_byte_enable(mem_write_byte_enable),
        .mem_address_1(mem_address_1),
        .mem_address_2(mem_address_2),
        .mem_write(mem_write)
    );

    task tick();
        #1 clk = 1;
        #1 clk = 0;
    endtask

    task cpu_reset();
        reset = 1;
        tick();
        reset = 0;
    endtask

    initial begin
        cpu_reset();
        cpu.rf.registers[1] = 12345;

        // andi x1, x1, 0 
        mem_read_result_1 = 32'b000000000000_00001_111_00001_0010011;
        tick();
        assert(cpu.rf.registers[1] == 0);

        // addi x1, x1, 1
        mem_read_result_1 = 32'b000000000001_00001_000_00001_0010011;
        tick();

        assert(cpu.control.alu_function == ADD);
        assert(cpu.control.rf_read_addr_a == 1);
        assert(cpu.control.rf_write_addr == 1);

        // addi x1, x1, 7
        mem_read_result_1 = 32'b000000000111_00001_000_00001_0010011;

        tick();
        assert(cpu.rf.registers[1] == 8);
        
        // nop
        // addi x0, x0, 0
        mem_read_result_1 = 32'b000000000000_00000_000_00000_0010011;

        tick();
        assert(cpu.rf.registers[1] == 8);
        tick();
        assert(cpu.rf.registers[1] == 8);

        // Test lw, load into x10, base register x1, offset 25
        // Address should be 25 + 8 = 33

        mem_read_result_2 = 32'd12345;
        mem_read_result_1 = 32'b00000011001_00001_010_01010_0000011;

        tick();

        assert(cpu.control.rf_read_addr_a == 1);
        assert(cpu.control.alu_use_imm == 1);
        assert(cpu.control.alu_input_imm == 25);
        assert(cpu.alu_out == 33);

        // nop
        // addi x0, x0, 0
        mem_read_result_1 = 32'b000000000000_00000_000_00000_0010011;
        tick();

        // x10 should be 12345
        assert(cpu.rf.registers[10] == 12345);

        // File based tests

        cpu_reset();

        $readmemh("build/test_programs/imm_arithmetic.hex", mem);
        repeat (1000) begin // TODO: stop on ebreak
            mem_read_result_1 = mem[mem_address_1[13:2]];
            tick();
        end
        assert(cpu.rf.registers[1] == 32'h123);
        assert(cpu.rf.registers[2] == 32'd13984);
        assert(cpu.rf.registers[3] == 32'd54);

        cpu_reset();

        $readmemh("build/test_programs/jump.hex", mem);
        repeat (100) begin
            mem_read_result_1 = mem[mem_address_1[13:2]];
            tick();
        end

        assert(cpu.rf.registers[1] == 5);
        assert(cpu.rf.registers[2] == 123);
        assert(cpu.rf.registers[5] == 20);

        cpu_reset();

        $readmemh("build/test_programs/branch.hex", mem);
        repeat (1000) begin
            mem_read_result_1 = mem[mem_address_1[13:2]];
            tick();
        end

        assert(cpu.rf.registers[1] == 5);
        assert(cpu.rf.registers[2] == 24);

        cpu_reset();
    end

endmodule