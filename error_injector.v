module error_injector (
    input [23:0] byte_in,
    input inject,
    input [4:0] position,
    output [23:0] byte_out
);
    assign byte_out = inject ? (byte_in ^ (24'h1 << position)) : byte_in;

endmodule