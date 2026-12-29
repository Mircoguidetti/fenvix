module s5(input clk, input rst, input push, input [31:0] vd, input [31:0][5:0] pd, input [31:0] wb, input [31:0][5:0] wp, output logic [63:0] r, output logic [6:0] f);
 logic [63:0] rdy, fr; // scoreboard: many set and clear in order
 always_ff @(posedge clk) if (rst) begin rdy <= '1; fr <= '1; end else begin for (int i = 0; i < 32; i++) if (vd[i]) begin rdy[pd[i]] <= 0; fr[pd[i]] <= 0; end for (int i = 0; i < 32; i++) if (wb[i]) rdy[wp[i]] <= 1; end
 assign r = rdy; always_comb begin f = 0; for (int i = 0; i < 64; i++) f += 7'(fr[i]); end
endmodule