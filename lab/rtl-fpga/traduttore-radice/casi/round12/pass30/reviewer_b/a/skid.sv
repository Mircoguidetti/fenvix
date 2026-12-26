// t - clk=2
module t #(parameter type T=logic [12:0])(input clk, rst_n, input iv, output logic ir, input T id, output logic ov, input or_, output T od);
 T s; logic sv; assign ir=!sv; always_ff @(posedge clk or negedge rst_n) if(!rst_n) {ov,sv}<='0; else begin if(iv&&ir&&ov&&!or_) sv<=1; else if(or_) sv<=0; if(!ov||or_) ov <= iv||sv; end
 always_ff @(posedge clk) begin if(ir) s<=id; if(!ov||or_) od <= sv?s:id; end
endmodule
