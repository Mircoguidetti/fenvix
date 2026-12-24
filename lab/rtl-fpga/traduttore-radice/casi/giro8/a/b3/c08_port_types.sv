module c08_port_types(input clk, input integer a, input byte b, input shortint c, input bit d, input longint e, output longint q); always @(posedge clk) q <= a + b * c - d + e;
endmodule
