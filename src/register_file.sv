module register_file(
    input logic[4:0] read_addr_a,
    input logic[4:0] read_addr_b,
    input logic[4:0] write_addr,
    input logic[31:0] write_value,
    input logic read_enable,
    input logic write_enable, // TODO: Replace with writing to zero register

    input logic clk,

    output logic[31:0] out_a,
    output logic[31:0] out_b
);

    logic [31:0] registers [1:31];

    // x0 is zero register
    assign out_a = (read_enable && read_addr_a != 0) ? registers[read_addr_a] : 0;
    assign out_b = (read_enable && read_addr_b != 0) ? registers[read_addr_b] : 0;

    always_ff @(posedge clk) begin
        if (write_enable && write_addr != 0) registers[write_addr] <= write_value;
    end

endmodule