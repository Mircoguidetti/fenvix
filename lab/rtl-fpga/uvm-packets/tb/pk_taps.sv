// Reads the rings of the logic at a stop and gives them to the host. In simulation this stands for the shell reading memories and
// registers by name while the chip is still. Bound to every pk_tile and pk_slave.
module pk_tile_tap #(parameter int S = 4);
  import pk_sim::*;
  import pk_types::*;
  localparam int M = (1 << S) - 1;
  int unsigned c_seen = 0, d_seen = 0;      // records already given (same count as c_rp, d_rp)
  always @(push) if (pk_tile.on) begin
    int unsigned c_end, d_end;
    c_end = c_seen + ((32'(pk_tile.c_wp) - c_seen) & (2 * M + 1));
    d_end = d_seen + ((32'(pk_tile.d_wp) - d_seen) & (2 * M + 1));
    if (c_end != c_seen) pk_push_ring();
    if (d_end != d_seen) pk_push_ring();
    for (; c_seen != c_end; c_seen++) begin
      automatic bit [81:0] h = pk_tile.c_head[c_seen & M];
      pk_push_tile(int'(pk_tile.id), 0, h);
      if (h[49]) for (int b = 0; b < 8; b++) if (h[41 + b]) pk_push_word(b, pk_tile.c_data[(c_seen & M) * 8 + b]);
    end
    for (; d_seen != d_end; d_seen++) begin
      automatic bit [81:0] h = pk_tile.d_head[d_seen & M];
      pk_push_tile(int'(pk_tile.id), 1, h);
      if (h[49]) for (int b = 0; b < 8; b++) if (h[41 + b]) pk_push_word(b, pk_tile.d_data[(d_seen & M) * 8 + b]);
    end
    if (pk_tile.err != 0) push_error();
    begin
      open_n[pk_tile.id] = $countones(pk_tile.oa_v) + $countones(pk_tile.ob_v) + $countones(pk_tile.oc_v) + $countones(pk_tile.od_v);
      stats[pk_tile.id] = '{pk_tile.u_watch.requests, pk_tile.u_watch.longest, pk_tile.upgrades, pk_tile.gives, pk_tile.u_watch.windows};
    end
  end

  function automatic bit old(bit [31:0] since); return cycle - since > pk_tile.max_open; endfunction
  function automatic void push_error();
    text_t t = '0;
    t.a_addr = pk_tile.x_a_addr; t.a_size = pk_tile.x_a_size; t.a_src = 4'(pk_tile.x_a_src); t.a_param = pk_tile.x_a_param;
    t.b_addr = pk_tile.x_b_addr; t.b_size = pk_tile.x_b_size; t.b_op = pk_tile.x_b_op; t.b_param = pk_tile.x_b_param;
    t.c_addr = pk_tile.x_c_addr; t.c_size = pk_tile.x_c_size; t.c_op = pk_tile.x_c_op; t.c_param = pk_tile.x_c_param; t.c_src = pk_tile.x_c_src;
    t.c_block = pk_tile.c_addr; t.d_block = pk_tile.d_req[31:0];
    t.d_op = pk_tile.x_d_op; t.d_src = pk_tile.x_d_src; t.d_param = pk_tile.x_d_param; t.d_sink = pk_tile.x_d_sink; t.e_sink = pk_tile.x_e_sink;
    t.window_from = pk_tile.u_watch.from; t.started = pk_tile.u_watch.started;
    // the request that today's bench would name: first channel A, then C, B, D; lowest source, address or sink first
    if (pk_tile.err[35]) begin
      for (int i = 3; i >= 0; i--) if (pk_tile.oa_v[i] && old(pk_tile.oa_cycle[i])) begin t.age_channel = 1; t.age_addr = pk_tile.oa_req[i][31:0]; t.age_since = pk_tile.oa_cycle[i]; end
    end else if (pk_tile.err[36]) begin
      for (int i = 3; i >= 0; i--) if (pk_tile.oc_v[i] && old(pk_tile.oc_cycle[i])) begin t.age_channel = 3; t.age_addr = pk_tile.oc_addr[i]; t.age_since = pk_tile.oc_cycle[i]; end
    end else if (pk_tile.err[37]) begin
      for (int i = 0; i < $bits(pk_tile.ob_v); i++)
        if (pk_tile.ob_v[i] && old(pk_tile.ob_cycle[i]) && (t.age_channel == 0 || pk_tile.ob_addr[i] < t.age_addr)) begin
          t.age_channel = 2; t.age_addr = pk_tile.ob_addr[i]; t.age_since = pk_tile.ob_cycle[i]; end
    end else if (pk_tile.err[38])
      for (int i = 7; i >= 0; i--) if (pk_tile.od_v[i] && old(pk_tile.od_cycle[i])) begin t.age_channel = 4; t.age_addr = pk_tile.od_addr[i]; t.age_since = pk_tile.od_cycle[i]; end
    pk_push_error(int'(pk_tile.id), 64'(pk_tile.err), 320'(t));
  endfunction
endmodule

module pk_slave_tap #(parameter int S = 6);
  import pk_sim::*;
  import pk_types::*;
  localparam int M = (1 << S) - 1;
  int unsigned seen = 0;
  function automatic bit [71:0] bank(int b, int s);
    case (b)
      0: return pk_slave.b0.words[s];
      1: return pk_slave.b1.words[s];
      2: return pk_slave.b2.words[s];
      3: return pk_slave.b3.words[s];
      4: return pk_slave.b4.words[s];
      5: return pk_slave.b5.words[s];
      6: return pk_slave.b6.words[s];
      default: return pk_slave.b7.words[s];
    endcase
  endfunction
  always @(push) if (pk_slave.on) begin
    int unsigned last;
    last = seen + ((32'(pk_slave.ep) - seen) & (2 * M + 1));
    if (last != seen) pk_push_ring();
    for (; seen != last; seen++) begin
      automatic bit [37:0] ev = pk_slave.event_q[seen & M];
      automatic bit [87:0] h = pk_slave.head[ev[5:0]];
      pk_push_bus(int'(pk_slave.id), int'(ev[37:6]), h);
      for (int b = 0; b < 8; b++) if (h[45 + b]) begin
        automatic bit [71:0] x = bank(b, int'(ev[5:0]));
        pk_push_bank(b, int'(x[71:64]), x[63:0]);
      end
    end
    pk_push_slots(int'(pk_slave.id), int'(pk_slave.last_slot));
    if (pk_slave.err != 0) begin
      automatic text_t t = '0;
      t.a_addr = pk_slave.x_addr; t.a_size = 4'(pk_slave.x_size); t.a_src = pk_slave.x_src; t.a_op = pk_slave.x_op; t.a_mask = pk_slave.x_mask;
      t.window_from = pk_slave.u_watch.from; t.started = pk_slave.u_watch.started;
      if (pk_slave.err[10])
        for (int i = 15; i >= 0; i--) if (pk_slave.o_v[i] && cycle - pk_slave.o_cycle[i] > pk_slave.max_open) begin
          t.age_channel = 1; t.age_addr = pk_slave.head[pk_slave.o_slot[i]][31:0]; t.age_since = pk_slave.o_cycle[i]; end
      pk_push_error(int'(pk_slave.id), 64'(pk_slave.err), 320'(t));
    end
    begin
      open_n[pk_slave.id] = $countones(pk_slave.o_v);
      stats[pk_slave.id] = '{pk_slave.u_watch.requests, pk_slave.u_watch.longest, 0, 0, pk_slave.u_watch.windows};
    end
  end
endmodule

bind pk_tile  pk_tile_tap  #(.S(S)) tap ();
bind pk_slave pk_slave_tap #(.S(S)) tap ();
