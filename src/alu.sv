// https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html#1-1-4-integer-computational-instructions

typedef enum {
	ADD,
	SUB,
	SLT, // Output 1 if a < b, else 0
	SLTU, // Unsigned version
	AND,
	OR,
	XOR,
	SLL, // shift left
	SRL, // shift right
	SRA, // shift right arithmetic,

	// Output 1 if relation holds, else 0
	COMPARE_EQ,
	COMPARE_NE,
	COMPARE_LT,
	COMPARE_LTU,
	COMPARE_GE,
	COMPARE_GEU
} ALU_FUNCTION;

module alu (
	input logic[31:0] a,
	input logic[31:0] b,
	input ALU_FUNCTION func,
	
	output logic[31:0] out
);

	always_comb begin
		case (func)
			ADD: out = $signed(a) + $signed(b);
			AND: out = a & b;
			SUB: out = $signed(a) - $signed(b);
			SLT: out = ($signed(a) < $signed(b)) ? 1 : 0;
			SLTU: out = ($unsigned(a) < $unsigned(b)) ? 1 : 0;
			OR: out = a | b;
			XOR: out = a ^ b;
			SLL: out = a << (b & 32'h0000001F);
			SRL: out = a >> (b & 32'h0000001F);
			SRA: out = a >>> (b & 32'h0000001F); // TODO: Check sign bit
			COMPARE_EQ: out = a == b ? 32'b1 : 32'b0;
			COMPARE_NE: out = a != b ? 32'b1 : 32'b0;
			COMPARE_LT: out = $signed(a) < $signed(b) ? 32'b1 : 32'b0;
			COMPARE_LTU: out = a < b ? 32'b1 : 32'b0;
			COMPARE_GE: out = $signed(a) >= $signed(b) ? 32'b1 : 32'b0;
			COMPARE_GEU: out = a >= b ? 32'b1 : 32'b0;
			default: out = a;
		endcase
	end
endmodule