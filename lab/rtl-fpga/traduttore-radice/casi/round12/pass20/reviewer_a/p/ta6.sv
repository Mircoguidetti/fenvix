
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task tk(input [1:0] k, input [7:0] v, output [7:0] r); case (k) 0: r = v; 1: r = ~v; 2: r = 1; endcase endtask logic [7:0] g; always_ff @(posedge clk) begin tk(a[1:0], b, g); o <= g; end logic [7:0] z, y; always_ff @(posedge clk) begin case (a[1:0]) 0: z = b; 1: z = ~b; 2: z = 1; endcase y <= z; end assign e = y;
endmodule
