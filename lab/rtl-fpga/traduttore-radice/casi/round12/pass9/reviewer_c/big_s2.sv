module s2 #(parameter N=256)(input clk, rst_n, input alloc, input [7:0] ai, input [23:0] at, input [23:0] lk, input inv, output logic hit, output logic [7:0] hi, output logic [31:0] rd, input [31:0] wd, output logic [7:0] vict);
 logic [N-1:0] vld, m; logic [23:0] tag[N]; logic [31:0] dat[N]; logic [N-1:0][3:0] age;
 for (genvar i=0;i<N;i++) begin assign m[i] = vld[i] & tag[i] == lk;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) vld[i] <= 0; else if (inv & m[i]) vld[i] <= 0; else if (alloc && ai == i) vld[i] <= 1;
  always_ff @(posedge clk) if (alloc && ai == i) begin tag[i] <= at; dat[i] <= wd; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) age[i] <= 0; else if (m[i]) age[i] <= 0; else if (age[i] != 15) age[i] <= age[i] + 1; end
 always_comb begin hit = |m; hi = 0; rd = 0; for (int i=0;i<N;i++) if (m[i]) begin hi = i; rd |= dat[i]; end end
 always_comb begin vict = 0; for (int i=0;i<N;i++) if (age[i] > age[vict]) vict = i; end
endmodule
