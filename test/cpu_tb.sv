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

        // TODO: Write random values to registers
    endtask

    task automatic run_program(
        input string path
    );
        longint unsigned cycle_count = 0;
        longint unsigned MAX_CYCLES = 1_000_000_000;

        $display("%s: Start program", path);

        cpu_reset();
        $readmemh(path, mem);

        while (cycle_count < MAX_CYCLES) begin
            // Instruction read
            mem_read_result_1 = mem[mem_address_1[13:2]];
            #1; // Time to decode and run instruction, compute load/store address and write value, etc

            if (cpu.decoder.final_opcode == OP_EBREAK) begin
                $display("%s: Stopped by program after %0d cycles", path, cycle_count);
                break;
            end

            // Data (load/store) read
            mem_read_result_2 = mem[mem_address_2[13:2]];

            // $display("=========");
            // $display("r22 (rs1): %b (%0d)", cpu.rf.registers[22], cpu.rf.registers[22]); // blt x22, x20, ...
            // $display("r20 (rs2): %b (%0d)", cpu.rf.registers[20], cpu.rf.registers[20]);
            // $display("r21 (sum): %b (%0d)", cpu.rf.registers[21], cpu.rf.registers[21]);
            // $display("pc      : %b (%0d)", cpu.fetch.pc, cpu.fetch.pc);
            // $display("ALU op: %d", cpu.control.alu_function);
            // $display("ALU out: %b", cpu.alu_out);
            // $display("is jump: %b", cpu.control.is_jump);
            // $display("is reg jump: %b", cpu.control.is_register_jump);
            // $display("is branch: %b", cpu.control.is_branch);
            // $display("branch taken: %b", cpu.fetch.branch_taken);

            // Data (load/store) write
            if (mem_write) begin
                if (mem_write_byte_enable[0]) mem[mem_address_2[13:2]][7:0] = mem_write_data[7:0];
                if (mem_write_byte_enable[1]) mem[mem_address_2[13:2]][15:8] = mem_write_data[15:8];
                if (mem_write_byte_enable[2]) mem[mem_address_2[13:2]][23:16] = mem_write_data[23:16];
                if (mem_write_byte_enable[3]) mem[mem_address_2[13:2]][31:24] = mem_write_data[31:24];
            end

            tick();
            cycle_count++;
        end

        assert(cycle_count < MAX_CYCLES) else $error("%s: Exceeded max cycles", path);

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

        run_program("build/test_programs/imm_arithmetic.hex");
        assert(cpu.rf.registers[1] == 32'h123);
        assert(cpu.rf.registers[2] == 32'd13984);
        assert(cpu.rf.registers[3] == 32'd54);
        assert(cpu.rf.registers[4] == 32'b00100100011101110100000000000000);
        assert(cpu.rf.registers[5] == 11);
        assert(cpu.rf.registers[6] == -13984);
        assert(cpu.rf.registers[7] == -437);

        run_program("build/test_programs/jump.hex");
        assert(cpu.rf.registers[1] == 5);
        assert(cpu.rf.registers[2] == 123);
        assert(cpu.rf.registers[5] == 20);

        run_program("build/test_programs/branch.hex");
        assert(cpu.rf.registers[1] == 5);
        assert(cpu.rf.registers[2] == 24);

        run_program("build/test_programs/loop.hex");
        assert(cpu.rf.registers[22] == 8000);
        assert(cpu.rf.registers[21] == 32004000)

        run_program("build/test_programs/load_store.hex");
        assert(cpu.rf.registers[1] == 1234);
        assert(cpu.rf.registers[2] == 532);
        assert(cpu.rf.registers[3] == 25);
        assert(mem[(128+12)/4] == 1623);

        $display("All tests passed");
    end

endmodule