module a4(input clk, input [3:0] sel, input [31:0] d, output logic [7:0] y, output logic [2:0] idx, output logic any, output [31:0] sw, output [5:0] pc);
always_comb begin idx = 0; any = 0; for (int i = 7; i >= 0; i--) if (d[i]) begin idx = 3'(i); any = 1; end end
always_comb unique casez (sel) 4'b1???: y = d[31:24]; 4'b01??: y = d[23:16]; 4'b001?: y = d[15:8]; 4'b0001: y = d[7:0]; default: y = 'x; endcase
assign sw = {<<8{d}}; assign pc = 6'($countones(d));
endmodule
