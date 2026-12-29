//C clk=6@1,en=6@2,ck=2@0
module case_415100420(input clk, input en, input ck, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
wire [7:0] v1 = a + a;
logic [7:0] q2; always_ff @(posedge en iff v1[0] or negedge rst) begin if (!rst) q2 <= 0; else begin q2 <= a; end end
logic [7:0] q3; always_ff @(negedge ck or negedge ck) begin if (!ck) q3 <= 5; else begin q3 <= v1; end end
always_ff @(posedge en) y0 <= q2 ^ {8{^a}};
always_comb y1 = q3;
assign y2 = (f ? q3 : q2) ^ q3;
endmodule
