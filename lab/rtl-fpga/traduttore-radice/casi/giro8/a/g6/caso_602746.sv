module caso_602746(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [8:0] i9u, input signed [8:0] i9s, input [11:0] i12u, input signed [11:0] i12s, input [15:0] i16u, input signed [15:0] i16s, input [30:0] i31u, input signed [30:0] i31s, input [31:0] i32u, input signed [31:0] i32s, input [32:0] i33u, input signed [32:0] i33s, output reg signed [31:0] q0, output reg signed [12:0] q1, output reg [47:0] q2, output reg [47:0] q3, output reg [64:0] q4, output reg [1:0] q5);
  typedef struct packed {logic signed [2:0] a; logic [4:0] b;} st;
  localparam signed [3:0] PS = -3; localparam [4:0] PU = 21; localparam PI = -7;
  st s; assign s = i9u; reg signed [5:0] m [0:3];
  function automatic signed [6:0] fs(input signed [4:0] x, input [3:0] y); fs = x - y; endfunction
  function automatic [8:0] fu(input [6:0] x, input signed [7:0] y); fu = x + y; endfunction
  function automatic signed [15:0] fm(input signed [2:0] x, input signed [9:0] y); fm = x * y; endfunction
  reg [19:0] v3;
  always @(posedge clk) begin
    m[i2u] <= i6s;
    q0 <= (((m[0] && 8'sd75) > ((i9s | i31s) | PU)) <<< 3);
    q1 <= (((i5s ? i1s : i3u) ? -((m[0] <= i7u[2])) : ~&(i31u[27:21])) - i9u);
    q2 <= $signed((-(0) ^ i9u));
    v3 = $unsigned(((i2s) - (i2u))); v3 += i6u; q3 <= v3;
    q4 <= (i6s) >= (i32s);
    case (((|(i12s) % fu(32'sd1825094689, '1)) >> 7)) i16u: q5 <= ((PS % (i31u ? '1 : i1s)) & (i6s[3:2] ? i2u : i32s)); i32u[26], -5: q5 <= ((i3s[2:2] ? (i3u % i6s) : i32s) >= i2u); default: q5 <= fs((-4 === i2s), i6s); endcase
  end
endmodule
