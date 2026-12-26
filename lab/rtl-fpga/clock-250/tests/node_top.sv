// The node of the torus between two rows of registers, for paths.py (the lane's thread measured it in the same way: 18 columns, the node of today, 6.71 ns).
module node_top #(parameter int NX=8, parameter int X=1, parameter int Y=1)(input clk, input [2:0] v, input [104:0] in, output logic [73:0] o, output logic [2:0] e);
 logic [2:0] rv; logic [104:0] r; logic oxv,oyv,av; logic [10:0] oxd,oyd; logic [7:0] oxr,oyr,ar; logic [15:0] oxw,oyw,aw; logic [2:0] ee;
 always_ff @(posedge clk) begin rv<=v; r<=in; o<={4'b0,av,ar,aw, oxv,oyv,oxr[2:0],oyr[2:0],oxd,oyd,oxw[7:0],oyw[7:0]}; e<=ee; end
 fnx_nodo #(.NX(NX),.X(X),.Y(Y)) u(.clk(clk),.attivo(1'b1),.l_v(rv[0]),.l_dst(r[10:0]),.l_rd(r[18:11]),.l_val(r[34:19]),
 .ix_v(rv[1]),.ix_dst(r[45:35]),.ix_rd(r[53:46]),.ix_val(r[69:54]),.iy_v(rv[2]),.iy_dst(r[80:70]),.iy_rd(r[88:81]),.iy_val(r[104:89]),
 .ox_v(oxv),.ox_dst(oxd),.ox_rd(oxr),.ox_val(oxw),.oy_v(oyv),.oy_dst(oyd),.oy_rd(oyr),.oy_val(oyw),.a_v(av),.a_rd(ar),.a_val(aw),.e_x(ee[0]),.e_y(ee[1]),.e_arr(ee[2]));
endmodule
