module case_10006023(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [8:0] i9u, input signed [8:0] i9s, input [11:0] i12u, input signed [11:0] i12s, input [15:0] i16u, input signed [15:0] i16s, input [30:0] i31u, input signed [30:0] i31s, input [31:0] i32u, input signed [31:0] i32s, input [32:0] i33u, input signed [32:0] i33s, output reg [64:0] q0, output reg [47:0] q1, output reg signed [32:0] q2, output reg signed [0:0] q3, output reg [6:0] q4, output reg [3:0] q5);
  typedef struct packed {logic signed [2:0] a; logic [4:0] b;} st;
  localparam signed [3:0] PS = -3; localparam [4:0] PU = 21; localparam PI = -7;
  st s; assign s = i9u; reg signed [5:0] m [0:3];
  function automatic signed [6:0] fs(input signed [4:0] x, input [3:0] y); fs = x - y; endfunction
  function automatic [8:0] fu(input [6:0] x, input signed [7:0] y); fu = x + y; endfunction
  function automatic signed [15:0] fm(input signed [2:0] x, input signed [9:0] y); fm = x * y; endfunction
  logic signed [33:0] c2; always_comb begin c2 = (((((i1u[0:0]) <= (i4u))) / ((i5s * m[2]))) ? i1s : $unsigned(i6u)); if (i12s) c2 = ((i7s) == (32'sd1475413374)); end
  logic signed [3:0] c4; always_comb begin c4 = (~&((i1s === i4u[3])) ? 35 : i6u); if ((((3'sd2 ** i6u)) % (i33s))) c4 = i31u; end
  always @(posedge clk) begin
    m[i2u] <= i6s;
    case ((fm(((i7u[2]) || (i2s)), |(m[2])) | ((i33s <<< 6) / i2u))) +((i1s <= i7s)): q0 <= (i32s[8] >>> 2); i16u[8:5], PU: q0 <= (((m[1] ? i2u : i4s) <= signed'(i4s[3])) ? i31u : i33u); default: q0 <= i33s; endcase
    case (((i33s || i9s) / $signed(i5u))) i31s: q1 <= i4u; (i3s ? i1s : i12u), -8: q1 <= 5'((i16s ? i3u : i3u)); default: q1 <= '1; endcase
    q2 <= c2;
    if ((i32s === (i3s / (((1'd1 ? i16s : m[3])) | (i5u))))) q3 <= 5'((((32'sd1495929428 * i9s) > ((i32u[26:20]) == (PS))) == 32'd3189734120)); else q3 <= |(i1s);
    q4 <= c4;
    q5 <= (((i33s > (i12s != i9s)) & i9u) === fm(i4s, i6u));
  end
endmodule
