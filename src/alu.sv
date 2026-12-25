// https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html#1-1-4-integer-computational-instructions

typedef enum {
	ADD,
	NOP
} ALU_FUNCTION;

module alu (
	input logic[31:0] a,
	input logic[31:0] b,
	input logic[31:0] immediate,
	input ALU_FUNCTION func,
	input logic use_immediate,
	
	output logic[31:0] out
);
	logic[31:0] adder_out;
	
	full_adder adder(
	 .a(a),
	 .b(use_immediate ? immediate : b),
	 .out(adder_out)
	);

	always_comb begin
		case (func)
			ADD: begin 
				out = adder_out;
			end
			default: out = a;
		endcase
	end
endmodule