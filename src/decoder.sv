module decoder(
    input logic[31:0] instruction,

    output ALU_FUNCTION alu_function
);

    logic[5:0] opcode;
    assign opcode = instruction[5:0];

    always_comb begin
        


    end

endmodule

