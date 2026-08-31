`timescale 1ns/1ps

module tb_crc8;

    reg clk, rst, en, inject;
    reg [4:0] position;
    reg [15:0] tx_data;

    wire [23:0] tx_frame, rx_frame;
    wire [7:0] crc_remainder;
    wire error;

    always #5 clk = ~clk;

    crc8_generator gen (
        .clk(clk),
        .rst(rst),
        .en(en),
        .data_in(tx_data),
        .frame_out(tx_frame)
    );

    error_injector injector (
        .byte_in(tx_frame),
        .inject(inject),
        .position(position),
        .byte_out(rx_frame)
    );

    crc8_checker checker (
        .clk(clk),
        .rst(rst),
        .en(en),
        .frame_in(rx_frame),
        .crc_remainder(crc_remainder),
        .error(error)
    );

    initial begin
        clk = 0;
        rst = 1;
        en = 0;
        inject = 0;
        position = 5'd3; 
        tx_data = 16'h0000;

        #15;
        rst = 0;
        #10;

        // Case 1 (no error)
        tx_data = 16'hA55A;
        inject = 0;
        en = 1;        
        @(posedge clk); 
        @(posedge clk); 
        #5; 

        $display("CASE 1:");
        $display("Original Data  = 0x%h", tx_data);
        $display("Encoded Frame  = 0x%h", tx_frame);
        $display("Received Frame = 0x%h", rx_frame);
        $display("CRC Remainder  = 0x%h", crc_remainder);
        if(error) $display("Error detected");
        else $display("No error ");
        
        // Case 2 (error injected)
        tx_data = 16'hA55A;
        inject  = 1;                 
        @(posedge clk); 
        @(posedge clk); 
        #5;

        $display("CASE 2:");
        $display("Original Data  = 0x%h", tx_data);
        $display("Encoded Frame  = 0x%h", tx_frame);
        $display("Received Frame = 0x%h", rx_frame);
        $display("CRC Remainder  = 0x%h", crc_remainder);
        if(error) $display("Error detected");
        else $display("No error ");
        
        #20;
        $finish;
    end

endmodule
