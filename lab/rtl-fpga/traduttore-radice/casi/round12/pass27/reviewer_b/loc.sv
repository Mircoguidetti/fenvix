module l1(input clk, input ck, input en, input [7:0] w, output logic [7:0] o);
wire g = clk & en;
always @(posedge clk) begin : sb static logic [7:0] acc = 248; automatic logic [7:0] loc; loc = 1; for (int j = 0; j < 3; j++) begin loc = loc + w; if (loc[j]) continue; acc = acc ^ loc; end o <= acc; end
endmodule
module l2(input clk, input ck, input en, input [7:0] w, output logic [7:0] o);
logic d; always_ff @(posedge ck) d <= ~d & en;
always @(negedge d) begin : sb static logic [7:0] acc = 248; automatic logic [7:0] loc; loc = 1; for (int j = 0; j < 3; j++) begin loc = loc + w; if (loc[j]) continue; acc = acc ^ loc; end o <= acc; end
endmodule
module l3(input clk, input ck, input en, input [7:0] w, output logic [7:0] o, output logic [7:0] q);
always @(posedge clk) begin : sb static logic [7:0] acc = 248; automatic logic [7:0] loc; loc = 1; for (int j = 0; j < 3; j++) begin loc = loc + w; if (loc[j]) continue; acc = acc ^ loc; end o <= acc; end
always_ff @(posedge ck) q <= sb.acc + 1;
endmodule
module l4(input clk, input ck, input en, input [7:0] w, output logic [7:0] o, output logic [7:0] q);
always @(posedge clk) begin : sb logic [7:0] acc; automatic logic [7:0] loc; loc = 1; loc = loc + w; if (loc[0]) acc = acc ^ loc; o <= acc; end
always_ff @(posedge ck) q <= sb.acc + 1;
endmodule
