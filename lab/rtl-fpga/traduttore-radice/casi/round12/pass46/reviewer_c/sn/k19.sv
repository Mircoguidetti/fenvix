module k19(input clk, input [2:0] s, input [7:0] d, output logic [7:0] q); // unique case true with priority
always_ff @(posedge clk) priority case (1'b1) s[0]: q <= d; s[1]: q <= ~d; s[2]: q <= d << 1; default: q <= q; endcase endmodule
