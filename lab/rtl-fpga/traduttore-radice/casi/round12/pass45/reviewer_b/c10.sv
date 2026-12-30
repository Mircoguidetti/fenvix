module c10(input clk, input rst_n, input [7:0] din, input vin, output logic [7:0] dout, output logic vout, output logic [2:0] st); // uart-ish with tasks
 typedef enum {S0, S1, S2, S3} s_t; s_t s; logic [3:0] bc; logic [9:0] sh; logic [2:0] dv; assign st = 3'(s);
 task go(input s_t t); s <= t; bc <= '0; endtask
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin go(S0); vout <= 0; dout <= 0; dv <= 0; sh <= '1; end else begin vout <= 0; dv <= dv + 1; if (&dv) unique case (s) S0: if (vin) begin sh <= {1'b1, din, 1'b0}; go(S1); end S1: begin sh <= {1'b1, sh[9:1]}; bc <= bc + 1; if (bc == 9) go(S2); end S2: begin dout <= dout ^ sh[8:1]; vout <= 1; go(S3); end S3: go(S0); endcase end endmodule
