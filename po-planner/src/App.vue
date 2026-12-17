<script setup>
import { ref } from "vue";

const revealed = ref(false);

function reveal() {
  revealed.value = true;
}
</script>

<template>
  <main :class="['experience', { revealed }]">
    <section v-if="!revealed" class="invite" aria-labelledby="invite-title">
      <div class="seal" aria-hidden="true">★</div>
      <p class="eyebrow">Incoming transmission</p>
      <h1 id="invite-title">You have a message.</h1>
      <p class="subtitle">It is personal. It is urgent. It cannot wait.</p>
      <button class="open-button" type="button" @click="reveal">
        <span>Open message</span>
        <span aria-hidden="true">↗</span>
      </button>
    </section>

    <section v-else class="show">
      <div class="noise" aria-hidden="true"></div>
      <header class="masthead">
        <p>NOW PLAYING</p>
        <p>ON EVERY SCREEN</p>
      </header>

      <div class="title-lockup">
        <p class="song">NEVER GONNA</p>
        <h1>GIVE YOU UP</h1>
      </div>

      <div class="stage">
        <iframe
          src="https://www.youtube.com/embed/dQw4w9WgXcQ?autoplay=1&mute=0&playsinline=1&rel=0"
          title="Never Gonna Give You Up"
          allow="autoplay; fullscreen; picture-in-picture"
          allowfullscreen
        ></iframe>
      </div>

      <footer class="ticker" aria-label="Rick Astley message">
        <div>
          <span>NEVER GONNA LET YOU DOWN</span>
          <span>NEVER GONNA RUN AROUND</span>
          <span>AND DESERT YOU</span>
          <span>NEVER GONNA LET YOU DOWN</span>
        </div>
      </footer>
    </section>
  </main>
</template>
