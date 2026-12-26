module booth #(parameter W=12)(input clk, input signed [W-1:0] a,b, output logic signed [2*W-1:0] p, output logic ok);
 wire [W:0] bx={b,1'b0}; logic signed [2*W-1:0] pp[W/2]; generate genvar i; for(i=0;i<W/2;i++) begin:g wire [2:0] s=bx[2*i+2-:3]; logic signed [W+1:0] t; always_comb unique case(s) 3'b000,3'b111:t=0; 3'b001,3'b010:t=a; 3'b011:t=a<<<1; 3'b100:t=-(a<<<1); 3'b101,3'b110:t=-a; endcase assign pp[i]=(2*W)'(t)<<<(2*i); end endgenerate
 logic signed [2*W-1:0] s; always_comb begin s=0; foreach(pp[k]) s+=pp[k]; end always_ff @(posedge clk) begin p<=s; ok<=s==a*b; end
endmodule
