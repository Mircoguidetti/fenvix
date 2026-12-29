module booth(input logic clk, input logic signed [15:0] a,b, output logic signed [31:0] p, output logic signed [31:0] ref_);
 logic [31:0] pp [8]; logic [31:0] s;
 always_comb begin s='0; for (int i=0;i<8;i++) begin logic [2:0] t; t = i==0?{b[1:0],1'b0}:b[2*i-1 +:3]; case (t) 3'b001,3'b010: pp[i]=32'(a); 3'b011: pp[i]=32'(a)<<<1; 3'b100: pp[i]=-(32'(a)<<<1); 3'b101,3'b110: pp[i]=-32'(a); default: pp[i]='0; endcase s = s + (pp[i]<<(2*i)); end end
 always_ff @(posedge clk) begin p<=s; ref_<=a*b; end
endmodule
