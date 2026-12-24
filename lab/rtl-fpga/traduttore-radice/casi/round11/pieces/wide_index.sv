module wide_index(input clk, input [7:0] a, input [7:0] d, input p, input q, output reg [7:0] y, output reg [7:0] z);
  reg [7:0] t [4], u [3]; always @* begin for (int i = 0; i < 4; i++) t[i] = d + i * 3; y = t[a]; end
  always @(posedge clk) if (p) begin if (q) begin u[0] = d; u[1] = d + 1; u[2] = ~d; if (d[0]) z <= u[a[3:0]]; else z <= u[a[1:0]] + 1; end end
endmodule
