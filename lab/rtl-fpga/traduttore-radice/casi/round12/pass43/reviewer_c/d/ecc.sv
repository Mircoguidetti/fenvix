// hamming secded 64/72 with constant functions building the masks, scrubber, 256 bit memory
module secded #(parameter int K = 64, parameter int R = 8) (input logic [K-1:0] d_i, output logic [K+R-1:0] cw_o, input logic [K+R-1:0] cw_i, output logic [K-1:0] d_o, output logic se, de);
 typedef logic [R-2:0][K-1:0] mask_t;
 function automatic mask_t gen(); int pos; pos = 1; gen = '0;
  for (int k = 0; k < K; k++) begin while ((pos & (pos-1)) == 0) pos++; for (int r = 0; r < R-1; r++) gen[r][k] = pos[r]; pos++; end endfunction
 localparam mask_t M = gen();
 function automatic logic [R-1:0] chk(logic [K-1:0] d); for (int r = 0; r < R-1; r++) chk[r] = ^(d & M[r]); chk[R-1] = ^{d, chk[R-2:0]}; endfunction
 assign cw_o = {chk(d_i), d_i};
 logic [R-1:0] syn; logic [K-1:0] fix;
 always_comb begin
  syn[R-2:0] = chk(cw_i[K-1:0]) ^ cw_i[K +: R-1]; syn[R-1] = ^cw_i;
  for (int k = 0; k < K; k++) begin automatic logic [R-2:0] col; for (int r = 0; r < R-1; r++) col[r] = M[r][k]; fix[k] = syn[R-1] && syn[R-2:0] == col; end
 end
 assign d_o = cw_i[K-1:0] ^ fix; assign se = syn[R-1]; assign de = ~syn[R-1] & |syn[R-2:0];
endmodule
module eccmem #(parameter int D = 256, L = 4) (input logic clk, rst_n, input logic we, re, input logic [$clog2(D)-1:0] wa, ra, input logic [L*64-1:0] wd, input logic [L*72-1:0] flip, output logic [L*64-1:0] rd, output logic rv, output logic [15:0] ce_cnt, output logic ue);
 (* ram_style = "ultra" *) logic [L*72-1:0] ram [D]; logic [L*72-1:0] cw, q; logic [L-1:0] se, de; logic re1; logic [7:0] sa; logic scr;
 for (genvar l = 0; l < L; l++) begin : g secded u (.d_i(wd[l*64+:64]), .cw_o(cw[l*72+:72]), .cw_i(q[l*72+:72]), .d_o(rd[l*64+:64]), .se(se[l]), .de(de[l])); end
 always_ff @(posedge clk) begin if (we) ram[wa] <= cw ^ flip; if (re | scr) q <= ram[re ? ra : sa]; end
 assign rv = re1; assign ue = |de;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin re1 <= 0; ce_cnt <= 0; sa <= 0; scr <= 0; end else begin re1 <= re; scr <= !re & !scr; if (scr) sa <= sa + 1; ce_cnt <= (&ce_cnt) ? ce_cnt : ce_cnt + 16'($countones(se)); end
endmodule
