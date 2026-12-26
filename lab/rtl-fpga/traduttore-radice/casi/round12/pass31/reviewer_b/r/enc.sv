module enc(input clk, input rst, input [7:0] d, input k, output logic [9:0] q, output logic rd); logic [5:0] a; logic [3:0] b; logic [2:0] ones; logic r1;
 function automatic [5:0] e5(input [4:0] x); case(x) 5'd0:e5=6'b100111; 5'd1:e5=6'b011101; 5'd2:e5=6'b101101; 5'd3:e5=6'b110001; 5'd7:e5=6'b111000; 5'd15:e5=6'b010111; 5'd28:e5=6'b001110; 5'd31:e5=6'b101011; default:e5={x[0],x[1],x[2],x[3],x[4],^x}; endcase endfunction
 function automatic [2:0] cnt(input [5:0] v); cnt=0; for(int i=0;i<6;i++) cnt+=v[i]; endfunction
 always_comb begin a=e5(d[4:0]); ones=cnt(a); r1=rd; if(ones!=3) begin if(rd) a=~a; r1=~rd; end else if(a==6'b111000&&rd) a=~a; case(d[7:5]) 0:b=4'b1011; 1:b=4'b1001; 2:b=4'b0101; 3:b=4'b1100; 4:b=4'b1101; 5:b=4'b1010; 6:b=4'b0110; default:b=k?4'b0111:4'b1110; endcase if(r1 && ($countones(b)!=2 || d[7:5]==3)) b=~b; end
 always_ff @(posedge clk) if(rst) begin q<=0; rd<=0; end else begin q<={a,b}; rd<= r1 ^ ($countones(b)!=2); end
endmodule
