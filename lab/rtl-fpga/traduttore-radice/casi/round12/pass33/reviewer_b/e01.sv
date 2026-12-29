module t(input clk, rst, input [7:0] a, b, input [3:0] n, input go, output reg [7:0] q, output reg [15:0] acc, output reg [7:0] lead, output [7:0] y, output reg [2:0] st);
  reg [7:0] stage; always @(posedge clk) begin stage = a + b; if (go) lead <= stage - 1; end
  always @(posedge clk) begin q <= stage ^ b; if (rst) st <= 0; else case (st) 0: if (go) st <= 1; 1: if (stage > 8'd200) st <= 2; else st <= 3; 2: st <= q[0] ? 4 : 1; 3: st <= 0; default: st <= st + go; endcase end
  wire [7:0] d = acc[7:0] / (a & 8'h3); assign y = d + q; always @(posedge clk) if (rst) acc <= 0; else acc <= acc + (st == 2 ? {8'd0, q} : 16'd3) + stage;
endmodule
