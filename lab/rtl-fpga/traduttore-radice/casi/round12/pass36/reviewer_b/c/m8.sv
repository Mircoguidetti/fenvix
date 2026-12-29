module m8(input clk, input rst, v, input [3:0] c, input signed [7:0] h0, output logic signed [7:0] y);
logic [3:0] a [2]; logic signed [3:0] w [2]; logic signed [7:0] p [1:2];
for (genvar i=0;i<2;i++) begin : g assign a[i] = 4'({4{v}}) + 4'(i); assign w[i] = c ^ 4'(i*3); logic signed [7:0] h; if (i == 0) assign h = h0; else assign h = p[i];
always_ff @(posedge clk) if (rst) begin p[i+1] <= '0; end else begin if (v) p[i+1] <= h + $signed({1'b0,a[i]}) * w[i]; end
end
assign y = p[2];
endmodule
