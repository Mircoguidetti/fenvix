module case_6021948(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [8:0] i9u, input signed [8:0] i9s, input [11:0] i12u, input signed [11:0] i12s, input [15:0] i16u, input signed [15:0] i16s, input [30:0] i31u, input signed [30:0] i31s, input [31:0] i32u, input signed [31:0] i32s, input [32:0] i33u, input signed [32:0] i33s, output reg signed [3:0] q0, output reg signed [31:0] q1, output reg [32:0] q2, output reg signed [0:0] q3, output reg signed [7:0] q4, output reg signed [3:0] q5);
  typedef struct packed {logic signed [2:0] a; logic [4:0] b;} st;
  localparam signed [3:0] PS = -3; localparam [4:0] PU = 21; localparam PI = -7;
  st s; assign s = i9u; reg signed [5:0] m [0:3];
  function automatic signed [6:0] fs(input signed [4:0] x, input [3:0] y); fs = x - y; endfunction
  function automatic [8:0] fu(input [6:0] x, input signed [7:0] y); fu = x + y; endfunction
  function automatic signed [15:0] fm(input signed [2:0] x, input signed [9:0] y); fm = x * y; endfunction
  reg signed [19:0] v3;
  wire [35:0] w5 = (+(((i2s >>> 9) / &(i3s))) | i16u);
  always @(posedge clk) begin
    m[i2u] <= i6s;
    if (i16u) q0 <= (((i6s ~^ 3'sh6) ? int'(i12u) : (m[0] + $unsigned(m[0]))) === ((i6s[2] ? i16u : i2u) ~^ ((i2u || i1s) >> 0))); else q0 <= (4'shf >= ($unsigned(fs(-2, i16s)) && (i4s * $onehot0(i31s))));
    q1 <= ((i7u || (8'sd206 == ((i31s) >= (i7u)))) <= {2{i9s}});
    q2 <= 17'(i33u);
    v3 = i1s[0]; v3 >>= m[3]; q3 <= v3;
    q4 <= (m[0] && ((-(i1s) - $signed(i31u[6:6])) <= (i2u ? i7s : (i32s <<< 2))));
    q5 <= w5;
  end
endmodule
