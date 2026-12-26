module ac(input clk, rst_n, input [3:0] req, output logic [3:0] gnt, output logic [1:0] ptr);
logic [7:0] dbl; logic [3:0] rot; always_comb begin dbl = {req, req} >> ptr; rot = dbl[3:0] & (~dbl[3:0] + 4'd1); dbl = {4'd0, rot} << ptr; gnt = dbl[7:4] | dbl[3:0]; end
always_ff @(posedge clk or negedge rst_n) if (~rst_n) ptr <= '0; else if (|gnt) for (int i = 0; i < 4; i++) if (gnt[i]) ptr <= 2'(i + 1);
endmodule
