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
    output logic[31:0] result
);
    assign mem_addr_out = addr;

    always_comb begin
        result = 0;

        if (enable && read_not_write) begin
            logic[31:0] unsigned_result;
            logic msb;

            case (size)
                0: begin
                    unsigned_result = mem_data_in & 32'hFF; 
                    msb = unsigned_result[7];
                    result = {is_signed ? {24{msb}} : 24'b0, unsigned_result};
                end
                1: begin
                    unsigned_result = mem_data_in & 32'hFFFF;
                    msb = unsigned_result[15];
                    result = {is_signed ? {16{msb}} : 16'b0, unsigned_result};
                end
                2: begin
                    result = mem_data_in;
                end
            endcase
        end
        else if (enable && !read_not_write) begin
            
        end
    end
endmodule
