
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
(* full_case, parallel_case *) wire q1; always @* case (a[1:0]) /* synopsys full_case parallel_case */ 0: o = 1; 1: o = 2; default: o = 3; endcase assign e = a[1:0] == 0 ? 1 : a[1:0] == 1 ? 2 : 3;
endmodule
