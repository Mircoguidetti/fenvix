module t(input logic clk, rst, input logic [7:0] req, input logic [7:0][3:0] prio, output logic [7:0] gnt, output logic [2:0] idx, output logic any);
 logic [2:0] ptr; logic [15:0] dbl, dgn; logic [3:0] best;
 function automatic logic [2:0] enc(input logic [7:0] v); enc = '0; foreach (v[i]) if (v[i]) enc |= i[2:0]; endfunction
 always_comb begin dbl = {req,req}; dgn = dbl & ~(dbl - 16'(1 << ptr)); gnt = dgn[15:8] | dgn[7:0]; any = |req; end
 always_comb begin best = 0; idx = enc(gnt); for (int i=0;i<8;i++) if (req[i] && prio[i] > best) begin best = prio[i]; idx = 3'(i); end end
 always_ff @(posedge clk) if (rst) ptr <= '0; else if (any) ptr <= enc(gnt) + 1'b1;
endmodule
