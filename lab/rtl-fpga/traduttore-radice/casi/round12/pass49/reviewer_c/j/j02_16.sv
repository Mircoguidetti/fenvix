//C j02 clk=2
// merge of two sorted sparse vectors with two pointers in one cycle, adds equal keys
package mp; typedef struct packed { logic v; logic [7:0] k; logic signed [7:0] d; } e_t; endpackage
module j02 import mp::*; #(parameter N = 16)(input clk, input e_t [N-1:0] a, b, output e_t [2*N-1:0] o, output logic [$clog2(N)+1:0] n);
  e_t [2*N-1:0] c; logic [$clog2(N):0] i, j; logic [$clog2(N)+1:0] m; logic av, bv;
  always_comb begin i = '0; j = '0; m = '0; c = '0;
    for (int s = 0; s < 2*N; s++) begin
      av = i < N && a[i[$clog2(N)-1:0]].v; bv = j < N && b[j[$clog2(N)-1:0]].v;
      if (!av && !bv) break;
      if (av && (!bv || a[i[$clog2(N)-1:0]].k < b[j[$clog2(N)-1:0]].k)) begin c[s] = a[i[$clog2(N)-1:0]]; i++; end
      else if (av && a[i[$clog2(N)-1:0]].k == b[j[$clog2(N)-1:0]].k) begin c[s] = a[i[$clog2(N)-1:0]]; c[s].d = a[i[$clog2(N)-1:0]].d + b[j[$clog2(N)-1:0]].d; i++; j++; end
      else begin c[s] = b[j[$clog2(N)-1:0]]; j++; end
      m++;
    end end
  always_ff @(posedge clk) begin o <= c; n <= m; end
endmodule
