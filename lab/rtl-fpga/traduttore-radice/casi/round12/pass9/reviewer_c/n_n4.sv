module n4(input clk, rst_n, input [7:0] req, input [7:0][7:0] w, output logic [7:0] gnt, output logic [2:0] idx, output logic [10:0] tot, output logic signed [8:0] diff, output logic [3:0] pop, output logic [63:0] ts);
 logic [7:0] mask, m; logic [7:0] cred [8]; logic [15:0] age [8];
 assign m = req & mask; assign gnt = |m ? m & (~m + 1) : req & (~req + 1);
 always_comb begin idx = 0; for (int i=0;i<8;i++) if (gnt[i]) idx = 3'(i); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) mask <= '1; else if (|req) mask <= ~((gnt - 1) | gnt);
 for (genvar i=0;i<8;i++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cred[i] <= 0; age[i] <= 0; end else begin cred[i] <= gnt[i] ? w[i] : cred[i] - (cred[i] != 0); age[i] <= req[i] & ~gnt[i] ? age[i] + 1 : 0; end
 always_comb begin tot = 0; for (int i=0;i<8;i++) tot += 11'(cred[i]); end
 assign diff = $signed({1'b0,cred[0]}) - $signed({1'b0,cred[1]}); assign pop = $countones(req);
 always_ff @(posedge clk) ts <= ts + 64'(age[idx] - age[0]);
endmodule
