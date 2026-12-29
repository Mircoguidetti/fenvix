module simd(input logic clk,rst, input logic [2:0] op, input logic [511:0] a,b, input logic [3:0] sh, input logic [63:0] mask, output logic [511:0] q, output logic signed [31:0] red);
 logic [511:0] r; logic signed [31:0] s;
 always_comb begin r='0; s='0;
  for (int i=0;i<64;i++) begin logic signed [7:0] x,y; logic signed [15:0] p; x=a[i*8+:8]; y=b[i*8+:8]; p=x*y;
   unique case(op) 0: r[i*8+:8]=x+y; 1: r[i*8+:8]= (9'(x)+9'(y) > 127)?8'd127:(9'(x)+9'(y) < -128)?-8'd128:8'(x+y); 2: r[i*8+:8]= x>y?x:y; 3: r[i*8+:8]= 8'((p + (16'sd1 <<< sh >>> 1)) >>> sh); 4: r[i*8+:8]=x<0?-x:x; default: r[i*8+:8]=x>>>sh[2:0]; endcase
   if (mask[i]) s += p; else r[i*8+:8]=a[i*8+:8]; end end
 always_ff @(posedge clk) if (rst) begin q<='0; red<=0; end else begin q<=r; red<=red+s; end
endmodule
