// loop conflicts on same reg array & variable shifts negative
module k3 (input logic clk, input logic [3:0] we, input logic [3:0][2:0] wa, input logic [3:0][15:0] wd, input logic [2:0] ra, output logic [15:0] rd, input logic signed [5:0] sh, input logic [31:0] v, output logic [31:0] o, p, output logic [7:0] md, output logic [7:0] pw);
 logic [15:0] rf [8]; always_ff @(posedge clk) begin for (int p = 0; p < 4; p++) if (we[p]) rf[wa[p]] <= wd[p]; end
 always_comb begin rd = rf[ra]; for (int p = 0; p < 4; p++) if (we[p] && wa[p] == ra) rd = wd[p]; end
 assign o = sh < 0 ? v >> -sh : v << sh; assign p = $signed(v) >>> (sh + 6'sd3); assign md = v % 10; assign pw = 3 ** v[2:0];
endmodule
