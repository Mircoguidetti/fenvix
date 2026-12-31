//C k01 clk=2
// twiddle ROM made by a constant function with real numbers, quantiser scale from a real parameter
package tw; localparam int N = 32; typedef logic signed [15:0] t_t [N]; localparam real PI = 3.14159265358979;
 function automatic t_t mk(input bit s); for (int i = 0; i < N; i++) mk[i] = 16'($rtoi((s ? -$sin(2.0*PI*i/(2*N)) : $cos(2.0*PI*i/(2*N))) * 32767.0)); endfunction
 localparam t_t C = mk(0), S = mk(1); endpackage
module k01 import tw::*; #(parameter real SC = 0.0078125, parameter int FB = 16, localparam int Q = int'(SC * 2.0**FB + 0.5))(input clk, input [4:0] k, input signed [15:0] ar, ai, br, bi, output logic signed [16:0] xr, xi, input signed [15:0] x, output logic signed [7:0] q);
  logic signed [15:0] c, s; logic signed [32:0] pr, pi; logic signed [47:0] m;
  always_ff @(posedge clk) begin c <= C[k]; s <= S[k]; pr <= br*c - bi*s; pi <= br*s + bi*c; xr <= ar + 17'(pr >>> 15); xi <= ai + 17'(pi >>> 15); end
  always_comb begin m = (x * Q + (1 << (FB-1))) >>> FB; q = m > 127 ? 8'sd127 : m < -128 ? -8'sd128 : 8'(m); end
endmodule
