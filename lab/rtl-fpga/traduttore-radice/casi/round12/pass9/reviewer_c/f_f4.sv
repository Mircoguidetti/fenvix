module f4(input clk, push, pop, rst_n, input [2:0] q, input [7:0] d, input [47:0] base, output logic [47:0] ea, output logic [63:0] k, output logic full);
 logic [3:0] wp[8], rp[8]; logic [31:0] used; assign used = 32'(wp[q]) - 32'(rp[q]); assign full = used == 15;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<8;i++) begin wp[i] <= 0; rp[i] <= 0; end else begin if (push && !full) wp[q] <= wp[q]+1; if (pop && wp[q] != rp[q]) rp[q] <= rp[q] + 1; end
 assign ea = base + 48'(used); assign k = {d, 24'd0, used};
endmodule
