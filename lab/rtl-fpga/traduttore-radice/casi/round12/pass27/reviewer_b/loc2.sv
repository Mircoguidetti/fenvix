module k1(input clk, input en, input [7:0] w, output logic [7:0] o);
logic s0; always_ff @(negedge clk) s0 <= en; wire g = clk & s0;
always @(negedge g) begin : sb automatic logic [7:0] loc; loc = 1; loc = loc + w; if (loc[0]) loc = loc ^ 3; o <= loc; end
endmodule
module k2(input clk, input en, input [7:0] w, output logic [7:0] o);
logic s0; always_ff @(negedge clk) s0 <= en; wire g = clk & s0;
always @(negedge g) begin : sb automatic logic [7:0] loc; loc = 1; for (int j = 0; j < 3; j++) begin loc = loc + w; if (loc[j]) continue; o <= loc; end end
endmodule
module k3(input clk, input en, input [7:0] w, output logic [7:0] o);
logic s0; always_ff @(negedge clk) s0 <= en; wire g = clk & s0;
always @(negedge g) begin : sb automatic logic [7:0] loc; loc = 1; for (int j = 0; j < 3; j++) begin loc = loc + w; if (loc[j]) continue; end o <= loc; end
endmodule
module k4(input clk, input en, input [7:0] w, output logic [7:0] o);
logic s0; always_ff @(posedge clk) s0 <= en; 
always @(negedge s0) begin : sb automatic logic [7:0] loc; loc = 1; for (int j = 0; j < 3; j++) begin loc = loc + w; if (loc[j]) continue; o <= loc; end end
endmodule
module k5(input clk, input en, input [7:0] w, output logic [7:0] o, q);
logic s0; always_ff @(negedge clk) s0 <= en; wire g = clk & s0; logic [7:0] w0; always @(posedge clk) w0 <= w;
always @(negedge g) begin : sb static logic [7:0] acc = 248; automatic logic [7:0] loc; loc = 1; for (int j = 0; j < 3; j++) begin loc = loc + w0; if (loc[j]) continue; acc = acc ^ loc; end o <= acc; end
always_ff @(posedge g) q <= sb.acc + 1;
endmodule
module k6(input clk, input en, input [7:0] w, output logic [7:0] o);
logic s0; always_ff @(negedge clk) s0 <= en; wire g = clk & s0;
always_ff @(posedge g) begin logic [7:0] loc; loc = w + 1; if (loc[0]) loc = loc ^ 3; o <= loc; end
endmodule
module k7(input clk, input en, input [7:0] w, output logic [7:0] o);
logic s0; always_latch if (!clk) s0 = en; wire g = clk & s0;
always_ff @(negedge g) begin automatic logic [7:0] loc; loc = w + 1; if (loc[0]) loc = loc ^ 3; o <= loc; end
endmodule
module k8(input clk, input en, input [7:0] w, output logic [7:0] o);
logic s0; always_ff @(posedge clk) s0 <= ~s0; 
always_ff @(posedge s0) begin automatic logic [7:0] loc; loc = w + 1; if (loc[0]) loc = loc ^ 3; o <= loc; end
endmodule
module k9(input clk, input en, input [7:0] w, output logic [7:0] o);
logic s0; always_ff @(negedge clk) s0 <= en; wire g = clk & s0;
always_ff @(negedge g) begin logic [7:0] loc; loc = w + 1; if (loc[0]) loc = loc ^ 3; o <= loc; end
endmodule
