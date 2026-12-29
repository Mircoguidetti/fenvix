module be_loop_256_8(input logic clk, input logic we, re, input logic [7:0] ra, wa, input logic [7:0] be, input logic [63:0] d, output logic [63:0] q);
 logic [63:0] m [256]; always_ff @(posedge clk) begin if (we) for (int i=0;i<8;i++) if (be[i]) m[wa][i*8+:8] <= d[i*8+:8]; end always_ff @(posedge clk) if (re) q <= m[ra];
endmodule
