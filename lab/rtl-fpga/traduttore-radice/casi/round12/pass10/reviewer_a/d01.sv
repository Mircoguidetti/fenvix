module d01(input clk, input [2:0] a, output reg [15:0] t, output reg [15:0] u, output reg [7:0] v, output reg signed [31:0] w);
  reg [7:0] n, o; reg [31:0] b; reg signed [31:0] sb, se;
  always @(posedge clk) begin
    n = a[0] ? 8'd9 : a[1] ? 8'd0 : 8'd200; o = a[1] ? 8'd0 : a[2] ? 8'd3 : 8'd0;
    t <= {n / o, n % o};
    if ((n / o) == 0) u <= 16'd7; else u <= 16'd9;
    v <= n >> {o, n};
    b = a[0] ? 0 : 2; sb = a[0] ? -1 : a[1] ? 0 : 3; se = a[2] ? -3 : a[1] ? -2 : 4;
    w <= sb ** se;
  end
endmodule
