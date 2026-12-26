// latch with a full case under an enable
module s3(input en, input [1:0] s, input [3:0] d, input k, output logic [3:0] y, output logic x, output logic [3:0] w);
 always_latch if(en) begin case(s) 0: y=d; 1: y=d<<1; 2: y=d>>1; 3: y=4'hf; endcase w=y+1; end
 always_latch begin if(en) x=k; if(!en && s==3) x=0; end
endmodule
