// double pumped MAC: clk2x drives the multiplier, phase found from a toggle, both clocks rise together
module dp_mac #(parameter int W = 8, parameter int A = 24) (input logic clk, clk2x, rst_n, input logic signed [1:0][W-1:0] a, input logic signed [W-1:0] b, input logic en, output logic signed [1:0][A-1:0] acc);
  logic tgl, t2, ph; logic signed [W-1:0] am, bm; logic signed [2*W-1:0] p; logic signed [2*W-1:0] p0; logic en1, en2;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) tgl <= 0; else tgl <= ~tgl;
  always_ff @(posedge clk2x or negedge rst_n) if (!rst_n) t2 <= 0; else t2 <= tgl;
  assign ph = tgl ^ t2;
  always_ff @(posedge clk2x) begin am <= signed'(ph ? a[1] : a[0]); bm <= b; p <= am * bm; p0 <= p; end
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin en1 <= 0; en2 <= 0; acc <= '0; end
    else begin en1 <= en; en2 <= en1; if (en2) begin acc[0] <= signed'(acc[0]) + A'(p0); acc[1] <= signed'(acc[1]) + A'(p); end end
endmodule
module a02 #(parameter int N = 16) (input logic clk, clk2x, rst_n, input logic signed [N-1:0][1:0][7:0] a, input logic signed [N-1:0][7:0] b, input logic [N-1:0] en, output logic signed [N-1:0][1:0][23:0] acc);
  dp_mac u [N-1:0] (.clk, .clk2x, .rst_n, .a, .b, .en, .acc);
endmodule
