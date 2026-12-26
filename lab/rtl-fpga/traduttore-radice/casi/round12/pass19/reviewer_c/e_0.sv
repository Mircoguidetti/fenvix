// ==w1
module t(input clk, input [3:0] d, output reg [7:0] hit);
  wire [7:0] pat = 8'hA5;
  genvar i;
  for (i = 0; i < 8; i++) begin : g
    always_ff @(posedge clk) if (d == pat[i +: 4]) hit[i] <= 1'b1; else hit[i] <= 1'b0;
  end
endmodule
// ==w2
module cmp(input [3:0] a, b, output y); assign y = a == b; endmodule
module t(input [3:0] d, output [7:0] hit);
  wire [7:0] pat; assign pat = 8'hA5;
  genvar i;
  for (i = 0; i < 8; i++) begin : g cmp c(.a(d), .b(pat[i +: 4]), .y(hit[i])); end
endmodule
// ==w3
module t(input clk, input [3:0] d, output reg [7:0] hit);
  logic [7:0] pat; always_comb pat = 8'hA5;
  always_ff @(posedge clk) begin hit <= 0; for (int i = 0; i < 8; i++) if (d == pat[i +: 4]) hit[i] <= 1'b1; end
endmodule
// ==w4
module t(input clk, input [3:0] d, output reg [7:0] hit);
  logic [7:0] pat = 8'hA5;
  always_ff @(posedge clk) begin hit <= 0; for (int i = 0; i < 8; i++) if (d == pat[i +: 4]) hit[i] <= 1'b1; end
endmodule
// ==w5
module t(input clk, input [3:0] d, output reg [7:0] hit);
  localparam [7:0] pat = 8'hA5;
  genvar i;
  for (i = 0; i < 8; i++) begin : g
    always_ff @(posedge clk) if (d == pat[i +: 4]) hit[i] <= 1'b1; else hit[i] <= 1'b0;
  end
endmodule
// ==w6
module win(input clk, input [7:0] pat, input [3:0] d, output reg [7:0] hit);
  genvar i;
  for (i = 0; i < 8; i++) begin : g
    always_ff @(posedge clk) if (d == pat[i +: 4]) hit[i] <= 1'b1; else hit[i] <= 1'b0;
  end
endmodule
module t(input clk, input [3:0] d, output [7:0] hit);
  wire [7:0] k = 8'hA5;
  win u(.clk(clk), .pat(k), .d(d), .hit(hit));
endmodule
// ==w7
module t(input clk, input [7:0] d, output reg [7:0] q);
  wire [15:0] cfg = 16'h1234;
  always_ff @(posedge clk) case (cfg[12 +: 8]) 8'h01: q <= d; default: q <= q + 1; endcase
endmodule
