module ga5(input clk, input [31:0] a, b, input [2:0] op, output logic [31:0] y, output logic z, n, v, c);
 logic [32:0] s; logic signed [31:0] sa; assign sa = a; always_comb begin s = {1'b0, a} + {1'b0, op[0] ? ~b : b} + op[0]; {c, y} = s; unique case (op) 3'd0, 3'd1: ; 3'd2: y = {31'b0, $signed(a) < $signed(b)}; 3'd3: y = {31'b0, a < b}; 3'd4: y = sa >>> b[4:0]; 3'd5: y = a >> b[4:0]; 3'd6: y = a << b[4:0]; 3'd7: y = {a[7:0], a[15:8], a[23:16], a[31:24]}; endcase z = ~|y; n = y[31]; v = (a[31] ^ s[31]) & (a[31] ~^ b[31] ^ op[0]); end
endmodule
