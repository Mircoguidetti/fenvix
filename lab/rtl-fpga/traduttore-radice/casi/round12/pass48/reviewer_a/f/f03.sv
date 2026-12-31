module t #(N=4)(input logic clk, rst_n, input logic [N-1:0] v, input logic [N-1:0][7:0] d, output logic [N-1:0][7:0] q, output logic [2:0] c, output logic [7:0] acc); logic [7:0] st [N]; logic [7:0] nx [N]; logic [2:0] cn; logic [7:0] t0;
 function void push(input logic [7:0] x); for (int i = N-1; i > 0; i--) nx[i] = nx[i-1]; nx[0] = x; cn = cn == N ? cn : cn + 1; endfunction
 task automatic flush(output logic [7:0] s); s = 0; foreach (nx[i]) begin s += nx[i]; nx[i] = 0; end cn = 0; endtask
 always_comb begin nx = st; cn = c; t0 = acc; for (int i = 0; i < N; i++) if (v[i]) push(d[i]); if (cn == N && v[0]) flush(t0); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= '{default: 0}; c <= 0; acc <= 0; end else begin st <= nx; c <= cn; acc <= t0; end
 always_comb foreach (q[i]) q[i] = st[i];
endmodule
