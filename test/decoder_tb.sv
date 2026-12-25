module decoder_tb();

    control_signals_t control;

    logic[31:0] instruction;

    decoder decoder (
        .instruction(instruction),
        .control(control)
    );

    initial begin

        instruction = 32'b000000000000_10101_000_01010_0010011;
        #1;
        assert(control.alu_function == ADD);
        assert(control.rf_write_addr == 5'b01010);
        assert(control.rf_read_addr_a == 5'b10101);

    end

endmodule