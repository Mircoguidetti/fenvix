module zero_width_value(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [8:0] i9u, input signed [8:0] i9s, input [11:0] i12u, input signed [11:0] i12s, input [15:0] i16u, input signed [15:0] i16s, input [30:0] i31u, input signed [30:0] i31s, input [31:0] i32u, input signed [31:0] i32s, input [32:0] i33u, input signed [32:0] i33s, output reg signed [7:0] q0, output reg signed [6:0] q1, output reg signed [0:0] q2, output reg signed [7:0] q3, output reg [31:0] q4, output reg [32:0] q5);
  typedef struct packed {logic signed [2:0] a; logic [4:0] b;} st;
  localparam signed [3:0] PS = -3; localparam [4:0] PU = 21; localparam PI = -7;
  st s; assign s = i9u; reg signed [5:0] m [0:3];
  function automatic signed [6:0] fs(input signed [4:0] x, input [3:0] y); fs = x - y; endfunction
  function automatic [8:0] fu(input [6:0] x, input signed [7:0] y); fu = x + y; endfunction
  function automatic signed [15:0] fm(input signed [2:0] x, input signed [9:0] y); fm = x * y; endfunction
  always @(posedge clk) begin
    case (i4s) (((PI >= i12s)) > (i5u[4:1])): q0 <= i1u; !(-6), -5: q0 <= (i4s ^ (4'd2 ** 8)); default: q0 <= i4s; endcase
    case ((i5u << 7)) (i1u ? (35 || i12s) : i4u[2]): q3 <= (i16s & i5u); (i3u || ((i7s) > (i1u[0]))), PI: q3 <= i6s; default: q3 <= int'(i1u); endcase
    if ($countones(((i16u != i3u[0]) >= i16s))) q4 <= i12s; else q4 <= (((~('1)) ^ ((i32u ^ i1s))) & i31s);
  end
endmodule

