module be_loop_1024_4(input logic clk, input logic we, re, input logic [9:0] ra, wa, input logic [3:0] be, input logic [31:0] d, output logic [31:0] q);
 logic [31:0] m [1024]; always_ff @(posedge clk) begin if (we) for (int i=0;i<4;i++) if (be[i]) m[wa][i*8+:8] <= d[i*8+:8]; end always_ff @(posedge clk) if (re) q <= m[ra];
endmodule
