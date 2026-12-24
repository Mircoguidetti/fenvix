module caso_602890(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [8:0] i9u, input signed [8:0] i9s, input [11:0] i12u, input signed [11:0] i12s, input [15:0] i16u, input signed [15:0] i16s, input [30:0] i31u, input signed [30:0] i31s, input [31:0] i32u, input signed [31:0] i32s, input [32:0] i33u, input signed [32:0] i33s, output reg [32:0] q0, output reg [32:0] q1, output reg [64:0] q2, output reg signed [31:0] q3, output reg [12:0] q4, output reg [3:0] q5);
  typedef struct packed {logic signed [2:0] a; logic [4:0] b;} st;
  localparam signed [3:0] PS = -3; localparam [4:0] PU = 21; localparam PI = -7;
  st s; assign s = i9u; reg signed [5:0] m [0:3];
  function automatic signed [6:0] fs(input signed [4:0] x, input [3:0] y); fs = x - y; endfunction
  function automatic [8:0] fu(input [6:0] x, input signed [7:0] y); fu = x + y; endfunction
  function automatic signed [15:0] fm(input signed [2:0] x, input signed [9:0] y); fm = x * y; endfunction
  logic signed [3:0] c2; always_comb begin c2 = (i4s === (i9s <<< 2)); if (i12u) c2 = ((i32s ^ i2u) + ((i2s) != ((i3s == i31s)))); end
  wire signed [10:0] w4 = ($unsigned(-((i2u === i33u))) ? (i7u >= i33s) : ((i9u ~^ 4'sh1) ? !((PU >>> i1s[0])) : i5u));
  logic [9:0] c5; always_comb begin c5 = (((unsigned'(i9u)) || (i4s)) || i33s); if ((i32u * (i16s ^ i7s))) c5 = |(((fu(1'sd1, '1)) % ((i9s[8:8] === i5s)))); end
  always @(posedge clk) begin
    m[i2u] <= i6s;
    q0 <= ((((i1s == m[3])) < ((byte'(i9u) === i4u)))) >= (((~&(i4u) === i33s) ? i5u : m[0]));
    q1 <= ((PU % ((i32s[19] | i2s) ? i2s : i6s)) ^ (((i5u) & (PI)) && i2u));
    q2 <= c2;
    if ((((i6s === i12u) | !(((2'sd0) & (i1s)))) != (i31s == (i33s[32:32] && fs(m[1], i1s))))) q3 <= (7'd2 ** m[2]); else q3 <= $unsigned(i4s);
    q4 <= w4;
    q5 <= c5;
  end
endmodule
