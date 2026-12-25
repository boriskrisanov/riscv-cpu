// https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html#1-1-4-integer-computational-instructions

typedef enum {
	ADD,
	SUB,
	SLT, // Output 1 if a < b, else 0
	AND,
	OR,
	XOR,
	SLL, // shift left
	SRL, // shift right
	SRA // shift right arithmetic
} ALU_FUNCTION;

module alu (
	input logic[31:0] a,
	input logic[31:0] b,
	input ALU_FUNCTION func,
	
	output logic[31:0] out
);
	// logic[31:0] adder_out;
	
	// full_adder adder(
	//  .a(a),
	//  .b(b),
	//  .out(adder_out)
	// );

	always_comb begin
		case (func)
			// ADD: begin 
			// 	out = adder_out;
			// end
			ADD: out = a + b;
			AND: out = a & b;
			SUB: out = a - b; // TODO: Use adder (or just use built in)
			SLT: out = (a < b) ? 1 : 0;
			OR: out = a | b;
			XOR: out = a ^ b;
			SLL: out = a << b;
			SRL: out = a >> b;
			SRA: out = a >>> b;
			default: out = a;
		endcase
	end
endmodule