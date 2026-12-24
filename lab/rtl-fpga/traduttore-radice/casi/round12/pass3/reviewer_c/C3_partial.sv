module C3_partial(input clk, input [1:0] s, input err, input [7:0] d, output logic [7:0] y, output logic done);
  logic [7:0] t [0:1];
  task automatic go;
    case (s)
      2'd0: t[0] <= 8'd0;
      default: begin
        t[0][0] <= d[7];
        if (err) begin t[0] <= 8'hf0; return; end
      end
    endcase
    done <= ~done;
  endtask
  always_ff @(posedge clk) go();
  assign y = t[0];
endmodule
