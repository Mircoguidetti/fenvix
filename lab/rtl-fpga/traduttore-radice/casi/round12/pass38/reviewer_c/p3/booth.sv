module booth #(parameter W=12)(input logic clk, input logic signed [W-1:0] a, b, output logic signed [2*W-1:0] p);
  logic signed [2*W-1:0] pp [W/2]; wire [W:0] bx = {b, 1'b0};
  for (genvar i=0;i<W/2;i++) always_comb unique case (bx[2*i+:3]) 3'b000,3'b111: pp[i] = '0; 3'b001,3'b010: pp[i] = (2*W)'(a) <<< 2*i; 3'b011: pp[i] = (2*W)'(a) <<< (2*i+1); 3'b100: pp[i] = -((2*W)'(a) <<< (2*i+1)); 3'b101,3'b110: pp[i] = -((2*W)'(a) <<< 2*i); endcase
  always_ff @(posedge clk) begin automatic logic signed [2*W-1:0] s = '0; foreach (pp[i]) s += pp[i]; p <= s; end
endmodule
