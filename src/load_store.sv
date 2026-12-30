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
                    case (addr[1:0]) // Byte within word
                        0: unsigned_result = mem_data_in[7:0];
                        1: unsigned_result = mem_data_in[15:8];
                        2: unsigned_result = mem_data_in[23:16];
                        3: unsigned_result = mem_data_in[31:24];
                    endcase
                    msb = unsigned_result[7];
                    result = {is_signed ? {24{msb}} : 24'b0, unsigned_result};
                end
                1: begin
                    logic[15:0] unsigned_result;
                    case (addr[1]) // Halfword within word (unaligned reads not supported for now)
                        0: unsigned_result = mem_data_in[15:0];
                        1: unsigned_result = mem_data_in[31:16];
                    endcase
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
                0: begin
                    mem_byte_write_enable = 4'b0001 << addr[1:0]; 
                    mem_data_out = write_value << (8 * addr[1:0]);
                end
                1: begin 
                    mem_byte_write_enable = addr[1] == 0 ? 4'b0011 : 4'b1100;
                    mem_data_out = write_value << (16 * addr[1]); 
                end
                2: begin
                    mem_byte_write_enable = 4'b1111;
                    mem_data_out = write_value;
                end
            endcase
            
        end
    end
endmodule
