module case_6038283(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [8:0] i9u, input signed [8:0] i9s, input [11:0] i12u, input signed [11:0] i12s, input [15:0] i16u, input signed [15:0] i16s, input [30:0] i31u, input signed [30:0] i31s, input [31:0] i32u, input signed [31:0] i32s, input [32:0] i33u, input signed [32:0] i33s, output reg [12:0] q0, output reg signed [31:0] q1, output reg signed [32:0] q2, output reg signed [23:0] q3, output reg [7:0] q4, output reg [64:0] q5);
  typedef struct packed {logic signed [2:0] a; logic [4:0] b;} st;
  localparam signed [3:0] PS = -3; localparam [4:0] PU = 21; localparam PI = -7;
  st s; assign s = i9u; reg signed [5:0] m [0:3];
  function automatic signed [6:0] fs(input signed [4:0] x, input [3:0] y); fs = x - y; endfunction
  function automatic [8:0] fu(input [6:0] x, input signed [7:0] y); fu = x + y; endfunction
  function automatic signed [15:0] fm(input signed [2:0] x, input signed [9:0] y); fm = x * y; endfunction
  reg [8:0] v2;
  logic [9:0] c3; always_comb begin c3 = i33u; if (i3s) c3 = ~(i32s); end
  always @(posedge clk) begin
    m[i2u] <= i6s;
    case (((i32u + (i32u ? PU : i12s)) ^ ((i16s) & (((i6u) + (i3u)))))) i3s: q0 <= ~((i32s ? i4s : (i5s[1] <<< 5'sd6))); (i33u & i5u), 4: q0 <= i4s; default: q0 <= (signed'(i1u[0:0]) ^ (i9s < i33s)); endcase
    q1 <= &(((i3s[0] * i9s) >>> 6));
    v2 = i16s; v2 &= ((i7u > i16u[15:14]) % (2'd3 << 8)); q2 <= v2;
    q3 <= c3;
    q4 <= ((((i1u) || (i32s)) >>> 7) > ((i5u ? (i32u <= i16s) : i1u[0]) ? (((i7s) + (i32u)) + i2s) : i4u));
    {q5} <= (i32s >>> PI);
  end
endmodule
