// systolic with blocking pipeline var in always_ff + skid buffer + valid/ready with last; param type
module d06 #(parameter type T=logic [7:0], parameter int L=3)(input logic clk, rst, input logic iv, input T i, output logic ir, output logic ov, output T o, input logic orr, output logic [L:0] occ);
 T d [L]; logic [L-1:0] v; logic [L:0] rd; T sk; logic skv; assign rd[L] = !skv; assign ir = rd[0];
 for (genvar g=0;g<L;g++) assign rd[g] = !v[g] | rd[g+1];
 always_ff @(posedge clk) if (rst) begin v <= '0; skv <= 0; end else begin for (int g=0;g<L;g++) if (rd[g]) begin v[g] <= g==0 ? iv : v[g-1]; if (g==0 ? iv : v[g-1]) d[g] <= g==0 ? i : d[g-1]; end
  if (!skv && v[L-1] && !orr) begin skv <= 1; sk <= d[L-1]; end else if (orr) skv <= 0; end
 assign ov = skv | v[L-1]; assign o = skv ? sk : d[L-1]; assign occ = {skv, v}; endmodule
