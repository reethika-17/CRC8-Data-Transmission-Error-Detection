module crc8_checker (
    input clk, rst, en,
    input [23:0] frame_in,
    output reg [7:0] crc_remainder,
    output reg error
);
    localparam [8:0] DIVISOR = 9'b1_0000_0111;

    reg [23:0] temp;
    integer i;    
    
    always @(*) begin  
        temp = frame_in;      
        for (i = 23; i >= 8; i = i - 1) begin
            if (temp[i])
                temp[i -: 9] = temp[i -: 9] ^ DIVISOR;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            crc_remainder <= 8'b0;
            error <= 1'b0;
        end
        else if (en) begin
            crc_remainder <= temp[7:0];
            error <= |temp[7:0];         
        end
    end

endmodule