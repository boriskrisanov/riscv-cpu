module load_store(
    input logic[31:0] mem_data_in,
    input logic[31:0] addr,
    input logic[1:0] size, // 0 = b, 1 = h, 2 = w
    input logic is_signed,
    input logic read_not_write, // 1 = read, 0 = write
    input logic enable,
    input logic[31:0] write_value,

    output logic[31:0] mem_addr_out,
    output logic[31:0] mem_data_out,
    output logic[3:0] mem_byte_write_enable,
    output logic[31:0] result
);
    assign mem_addr_out = addr;

    always_comb begin
        result = 0;
        mem_data_out = 0;
        mem_byte_write_enable = 0;

        if (enable && read_not_write) begin
            logic msb;

            case (size)
                0: begin
                    logic[7:0] unsigned_result;
                    unsigned_result = mem_data_in[7:0];
                    msb = unsigned_result[7];
                    result = {is_signed ? {24{msb}} : 24'b0, unsigned_result};
                end
                1: begin
                    logic[15:0] unsigned_result;
                    unsigned_result = mem_data_in[15:0];
                    msb = unsigned_result[15];
                    result = {is_signed ? {16{msb}} : 16'b0, unsigned_result};
                end
                2: begin
                    result = mem_data_in;
                end
            endcase
        end
        else if (enable && !read_not_write) begin
            case (size)
                0: mem_byte_write_enable = 4'b0001; 
                1: mem_byte_write_enable = 4'b0011; 
                2: mem_byte_write_enable = 4'b1111; 
            endcase
            mem_data_out = write_value;
        end
    end
endmodule
