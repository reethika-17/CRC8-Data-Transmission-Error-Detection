module crc8_generator(
    input clk, rst, en,
    input [15:0] data_in,
    output reg [23:0] frame_out
);
    localparam [8:0] DIVISOR = 9'b1_0000_0111; // x^8 + x^2 + x + 1

    reg [23:0] temp;
    integer i;

    always @(*) begin        
        temp = {data_in, 8'b00000000};
        for (i = 23; i >= 8; i = i - 1) begin
            if (temp[i])
                temp[i -: 9] = temp[i -: 9] ^ DIVISOR;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst)
            frame_out <= 24'b0;
        else if (en)
            frame_out <= {data_in, temp[7:0]};
    end

endmodule