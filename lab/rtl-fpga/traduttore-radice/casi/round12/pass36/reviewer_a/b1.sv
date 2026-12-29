// MAC with different width signed/unsigned, mixed expressions
module b1 #(parameter int N=4, W=8)(input logic clk, input logic [N-1:0][W-1:0] a, input logic signed [N-1:0][W-1:0] b, input logic sg, input logic [1:0] md, output logic signed [31:0] acc, output logic [7:0] o8, output logic signed [8:0] o9, output logic [63:0] pr, output logic signed [15:0] sh);
 logic signed [31:0] s; logic signed [W:0] ax [N]; 
 always_comb begin s = 0; for (int i=0;i<N;i++) begin ax[i] = $signed({sg & a[i][W-1], a[i]}); s += ax[i] * $signed(b[i]); end end
 always_ff @(posedge clk) begin acc <= md[1] ? s : acc + s; 
  case (md) 0: o8 <= acc > 127 ? 8'd127 : acc < -128 ? -8'sd128 : acc[7:0]; 1: o8 <= (acc + (1<<<3)) >>> 4; 2: o8 <= acc / 3; default: o8 <= acc % 7; endcase
  o9 <= $signed(a[0]) - $signed(b[1]) + (a[2] < b[3]); pr <= {a,b} * {b,a} + 64'(s); sh <= $signed(a[1:0]) >>> b[0][3:0]; end
endmodule
