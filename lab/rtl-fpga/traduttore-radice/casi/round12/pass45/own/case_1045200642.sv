//C clk=2@0,en=2@0
module case_1045200642(input clk, input en, input f, input [7:0] a, output logic [7:0] o, output [7:0] y);
logic d0 = 0; always @(posedge en) d0 = 1;
logic l1 = 1; always_latch if (clk) l1 = 1;
logic [1:0] n2; logic z2; always @(posedge d0) begin n2 = n2 + 0; z2 <= n2[1]; end
logic d3 = 1; always @(posedge l1) d3 <= 0;
logic l4 = 1; always_latch if (!l1) l4 = d0;
logic [7:0] dead; always @(posedge clk) dead <= dead;
logic [7:0] m [8]; always @(negedge l1) if (1) m[a[2:0]] <= o + a;
logic [7:0] q;
always @(negedge l1) if (l4) o <= o ^ a;
always @(posedge l1 iff a[1] or posedge en) if (en) q <= 0; else if (d3) q <= {q[6:0], l1};
assign y = {q[6:0], z2};
endmodule
