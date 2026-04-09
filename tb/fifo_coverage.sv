class fifo_coverage;

  covergroup cg_fifo_function with function sample(transaction tr);
    option.per_instance = 1;

    cp_op_kind: coverpoint classify_op(tr) {
      bins idle                 = {0};
      bins write_accepted       = {1};
      bins read_accepted        = {2};
      bins simultaneous_accept  = {3};
      bins write_blocked_full   = {4};
      bins read_blocked_empty   = {5};
      bins wr_rd_at_full        = {6};
      bins wr_rd_at_empty       = {7};
      bins other                = {8};
    }

    cp_level: coverpoint tr.counter {
      bins empty_bin = {0};
      bins low_bin   = {[1:(`BUF_SIZE/2)-1]};
      bins mid_bin   = {`BUF_SIZE/2};
      bins high_bin  = {[(`BUF_SIZE/2)+1:`BUF_SIZE-1]};
      bins full_bin  = {`BUF_SIZE};
    }

    cp_flags: coverpoint {tr.full, tr.empty} {
      bins empty_state  = {2'b01};
      bins active_state = {2'b00};
      bins full_state   = {2'b10};
      illegal_bins bad_state = {2'b11};
    }

    cp_wdptr: coverpoint tr.wdptr {
      bins all_ptrs[] = {[0:`BUF_SIZE-1]};
      bins wrap       = (`BUF_SIZE-1 => 0);
    }

    cp_rdptr: coverpoint tr.rdptr {
      bins all_ptrs[] = {[0:`BUF_SIZE-1]};
      bins wrap       = (`BUF_SIZE-1 => 0);
    }

    cp_datain: coverpoint tr.datain iff (write_accepted(tr)) {
      bins zero     = {8'h00};
      bins all_ones = {8'hFF};
      bins low[]    = {[8'h01:8'h1F]};
      bins mid[]    = {[8'h20:8'hDF]};
      bins high[]   = {[8'hE0:8'hFE]};
    }

    cp_dataout: coverpoint tr.dataout iff (read_accepted(tr)) {
      bins zero     = {8'h00};
      bins all_ones = {8'hFF};
      bins low[]    = {[8'h01:8'h1F]};
      bins mid[]    = {[8'h20:8'hDF]};
      bins high[]   = {[8'hE0:8'hFE]};
    }

    cp_counter_transition: coverpoint tr.counter {
      bins fill_last_step  = (`BUF_SIZE-1 => `BUF_SIZE);
      bins drain_last_step = (1 => 0);
      bins stay_empty      = (0 => 0);
      bins stay_full       = (`BUF_SIZE => `BUF_SIZE);
    }

    cross_op_level: cross cp_op_kind, cp_level;
    cross_op_flags: cross cp_op_kind, cp_flags;
  endgroup

  function new();
    cg_fifo_function = new();
  endfunction

  function bit write_accepted(transaction tr);
    return tr.wr && !tr.full;
  endfunction

  function bit read_accepted(transaction tr);
    return tr.rd && !tr.empty;
  endfunction

  function int classify_op(transaction tr);
    if (!tr.wr && !tr.rd)
      return 0;
    if (tr.wr && !tr.rd && !tr.full)
      return 1;
    if (!tr.wr && tr.rd && !tr.empty)
      return 2;
    if (tr.wr && tr.rd && !tr.full && !tr.empty)
      return 3;
    if (tr.wr && !tr.rd && tr.full)
      return 4;
    if (!tr.wr && tr.rd && tr.empty)
      return 5;
    if (tr.wr && tr.rd && tr.full)
      return 6;
    if (tr.wr && tr.rd && tr.empty)
      return 7;
    return 8;
  endfunction

  function void sample(transaction tr);
    cg_fifo_function.sample(tr);
  endfunction

endclass