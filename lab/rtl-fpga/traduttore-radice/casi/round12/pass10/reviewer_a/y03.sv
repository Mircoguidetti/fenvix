// a constant value for a position, for a divisor and for a loop limit that Verilator folds: which NOTEs come out?
module y03 #(parameter W = 16)(input clk, input [W-1:0] a, output reg [W-1:0] s, output reg [W-1:0] t, output [W-1:0] u);
  localparam integer H = W / 2;
  wire [4:0] ten = 5'd10;
  reg [3:0] dig [0:3];
  integer i; reg [W-1:0] x;
  always @(posedge clk) begin
    x = a;
    for (i = 0; i < 4; i = i + 1) begin
      dig[i] <= x % ten;
      x = x / ten;
    end
    s <= {dig[3], dig[2], dig[1], dig[0]};
  end
  always @(posedge clk) t <= a / (H[W-1:0]);
  assign u = a / ten[3:0];
endmodule
