module d02(input clk, input [2:0] a, output reg [15:0] t, output reg [31:0] u, output reg [7:0] v, output reg [39:0] w, output reg [3:0] c, output reg [31:0] z);
  reg [31:0] mem [0:4]; reg [31:0] idx; reg [39:0] vec;
  localparam [4:0][7:0] P = 40'h1234567890;
  always @(posedge clk) begin
    idx = a[0] ? 32'd40 : a[1] ? 32'd3 : 32'hffffffff;
    vec = a[2] ? 40'h81_2345_6789 : 40'h00_0000_ffff;
    t <= vec[idx +: 16];
    u <= P[idx];
    v <= vec[idx -: 8];
    w <= vec << idx;
    c <= vec[a*8 +: 4];
    z <= $clog2(idx) + $countones(vec);
  end
endmodule
