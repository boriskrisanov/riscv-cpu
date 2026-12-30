module riscv_tests_tb();
    logic clk;
    logic[31:0] mem_read_result_1;
    logic[31:0] mem_read_result_2;
    logic reset;

    logic[31:0] mem_write_data;
    logic[31:0] mem_address_1;
    logic[31:0] mem_address_2;
    logic mem_write;
    logic[3:0] mem_write_byte_enable;

    localparam ADDR_BITS = 15; // 32KB
    logic[31:0] mem[0:((1 << ADDR_BITS -2) - 1)];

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

    task automatic run_program(
        input string path
    );
        
    endtask

    initial begin
        string path;
        automatic longint unsigned cycle_count = 0;
        localparam longint unsigned MAX_CYCLES = 1_000_000_000;

        if (!$value$plusargs("program=%s", path)) $fatal(1, "missing +program=<file.hex>");
        $readmemh(path, mem);

        cpu_reset();



        $display("%s: Start program", path);

        cpu_reset();
        $readmemh(path, mem);

        while (cycle_count < MAX_CYCLES) begin
            // Instruction read
            mem_read_result_1 = mem[mem_address_1[ADDR_BITS-1:2]];
            #1; // Time to decode and run instruction, compute load/store address and write value, etc

            if (cpu.decoder.final_opcode == OP_EBREAK) begin
                $display("%s: Stopped by program after %0d cycles", path, cycle_count);
                break;
            end

            // Data (load/store) read
            mem_read_result_2 = mem[mem_address_2[ADDR_BITS-1:2]];

            // Data (load/store) write
            if (mem_write) begin
                if (mem_write_byte_enable[0]) mem[mem_address_2[ADDR_BITS-1:2]][7:0] = mem_write_data[7:0];
                if (mem_write_byte_enable[1]) mem[mem_address_2[ADDR_BITS-1:2]][15:8] = mem_write_data[15:8];
                if (mem_write_byte_enable[2]) mem[mem_address_2[ADDR_BITS-1:2]][23:16] = mem_write_data[23:16];
                if (mem_write_byte_enable[3]) mem[mem_address_2[ADDR_BITS-1:2]][31:24] = mem_write_data[31:24];
            end

            tick();
            cycle_count++;
        end

        assert(cycle_count < MAX_CYCLES) else $error("%s: Exceeded max cycles", path);
        assert(cpu.rf.registers[31] == 1) else $error("%s failed: case %0d", path, cpu.rf.registers[31]);
        $display("%s passed", path);
    end

endmodule
